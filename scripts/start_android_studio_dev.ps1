param(
  [int]$BackendPort = 8080,
  [int]$MongoPort = 27017
)

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$backendDir = Join-Path $repoRoot 'backend'
$backendScript = Join-Path $backendDir 'run_server_dev.ps1'
$stateDir = Join-Path $repoRoot '.dev'
$logsDir = Join-Path $stateDir 'logs'
$mongoDataDir = Join-Path $stateDir 'mongo-data'
$stateFile = Join-Path $stateDir 'android-studio-dev.json'
$mongoConnectionString = "mongodb://localhost:$MongoPort/down_the_aisle"

New-Item -ItemType Directory -Path $stateDir -Force | Out-Null
New-Item -ItemType Directory -Path $logsDir -Force | Out-Null

function Test-PortListening {
  param(
    [Parameter(Mandatory = $true)]
    [int]$Port
  )

  $client = New-Object System.Net.Sockets.TcpClient

  try {
    $asyncResult = $client.BeginConnect('127.0.0.1', $Port, $null, $null)
    if (-not $asyncResult.AsyncWaitHandle.WaitOne(1000, $false)) {
      return $false
    }

    $client.EndConnect($asyncResult) | Out-Null
    return $true
  } catch {
    return $false
  } finally {
    $client.Dispose()
  }
}

function Wait-ForPort {
  param(
    [Parameter(Mandatory = $true)]
    [int]$Port,

    [int]$TimeoutSeconds = 30
  )

  $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
  while ((Get-Date) -lt $deadline) {
    if (Test-PortListening -Port $Port) {
      return $true
    }

    Start-Sleep -Seconds 1
  }

  return $false
}

function Get-PortOwner {
  param(
    [Parameter(Mandatory = $true)]
    [int]$Port
  )

  $connection = Get-NetTCPConnection `
    -LocalPort $Port `
    -State Listen `
    -ErrorAction SilentlyContinue |
    Select-Object -First 1

  $processId = $null
  if ($connection) {
    $processId = $connection.OwningProcess
  } else {
    $netstatMatch = netstat -ano -p tcp |
      Select-String ":$Port\s+.*LISTENING" |
      Select-Object -First 1

    if ($netstatMatch) {
      $columns = (($netstatMatch.ToString() -replace '\s+', ' ').Trim()) -split ' '
      $processId = [int]$columns[-1]
    }
  }

  if (-not $processId) {
    return $null
  }

  $process = Get-Process `
    -Id $processId `
    -ErrorAction SilentlyContinue

  return [pscustomobject]@{
    Port = $Port
    ProcessId = $processId
    ProcessName = if ($process) { $process.ProcessName } else { 'Unknown' }
  }
}

function Get-MongodPath {
  $command = Get-Command mongod.exe -ErrorAction SilentlyContinue
  if ($command) {
    return $command.Source
  }

  $installRoots = @()
  foreach ($programFilesPath in @($env:ProgramFiles, ${env:ProgramFiles(x86)})) {
    if (-not $programFilesPath) {
      continue
    }

    $candidateRoot = Join-Path $programFilesPath 'MongoDB\Server'
    if (Test-Path $candidateRoot) {
      $installRoots += $candidateRoot
    }
  }

  foreach ($installRoot in $installRoots) {
    $match = Get-ChildItem `
      -Path $installRoot `
      -Directory `
      -ErrorAction SilentlyContinue |
      Sort-Object Name -Descending |
      ForEach-Object { Join-Path $_.FullName 'bin\mongod.exe' } |
      Where-Object { Test-Path $_ } |
      Select-Object -First 1

    if ($match) {
      return $match
    }
  }

  return $null
}

function Start-MongoIfNeeded {
  param(
    [Parameter(Mandatory = $true)]
    [int]$Port
  )

  if (Test-PortListening -Port $Port) {
    $owner = Get-PortOwner -Port $Port
    Write-Host "MongoDB is already listening on port $Port ($($owner.ProcessName) #$($owner.ProcessId))."
    return [pscustomobject]@{
      Mode = 'existing'
    }
  }

  foreach ($serviceName in @('MongoDB', 'MongoDBServer', 'mongod')) {
    $service = Get-Service -Name $serviceName -ErrorAction SilentlyContinue
    if (-not $service) {
      continue
    }

    $startedByScript = $service.Status -ne 'Running'
    if ($startedByScript) {
      Write-Host "Starting MongoDB service '$serviceName'..."
      Start-Service -Name $serviceName
    } else {
      Write-Host "MongoDB service '$serviceName' is already running."
    }

    if (-not (Wait-ForPort -Port $Port -TimeoutSeconds 30)) {
      if ($startedByScript) {
        throw "MongoDB service '$serviceName' did not start listening on port $Port."
      }

      Write-Warning "MongoDB service '$serviceName' is running but not listening on port $Port. Falling back to a local dev mongod process."
      continue
    }

    return [pscustomobject]@{
      Mode = 'service'
      Name = $serviceName
      StartedByScript = $startedByScript
    }
  }

  $mongodPath = Get-MongodPath
  if (-not $mongodPath) {
    throw 'Could not find MongoDB. Install MongoDB or create a MongoDB Windows service first.'
  }

  New-Item -ItemType Directory -Path $mongoDataDir -Force | Out-Null
  $mongoLog = Join-Path $logsDir 'mongo.log'
  $mongoCommand = "& '$mongodPath' " +
    "--dbpath `"$mongoDataDir`" " +
    "--port $Port " +
    "--bind_ip 127.0.0.1 " +
    "--logpath `"$mongoLog`" " +
    '--logappend'

  Write-Host "Starting MongoDB from '$mongodPath'..."
  $mongoProcess = Start-Process `
    -FilePath 'powershell.exe' `
    -ArgumentList @(
      '-NoProfile',
      '-ExecutionPolicy',
      'Bypass',
      '-Command',
      $mongoCommand
    ) `
    -PassThru `
    -WindowStyle Hidden

  if (-not (Wait-ForPort -Port $Port -TimeoutSeconds 30)) {
    throw "MongoDB process started but port $Port never opened. Check $mongoLog"
  }

  return [pscustomobject]@{
    Mode = 'process'
    ProcessId = $mongoProcess.Id
    LogPath = $mongoLog
    BinaryPath = $mongodPath
    DataPath = $mongoDataDir
    Port = $Port
  }
}

function Start-BackendIfNeeded {
  param(
    [Parameter(Mandatory = $true)]
    [int]$Port
  )

  if (Test-PortListening -Port $Port) {
    $owner = Get-PortOwner -Port $Port
    Write-Host "Backend is already listening on port $Port ($($owner.ProcessName) #$($owner.ProcessId))."
    return [pscustomobject]@{
      Mode = 'existing'
      ProcessId = $owner.ProcessId
    }
  }

  if (-not (Test-Path $backendScript)) {
    throw "Backend start script not found: $backendScript"
  }

  $backendCommand = "& { " +
    "Set-Location -LiteralPath '$backendDir'; " +
    "`$env:MONGO_CONNECTION_STRING = '$mongoConnectionString'; " +
    "& '$backendScript' }"
  $backendStdoutLog = Join-Path $logsDir 'backend.out.log'
  $backendStderrLog = Join-Path $logsDir 'backend.err.log'

  foreach ($logPath in @($backendStdoutLog, $backendStderrLog)) {
    if (Test-Path $logPath) {
      Remove-Item $logPath -Force
    }
  }

  Write-Host "Starting backend on port $Port..."
  $backendProcess = Start-Process `
    -FilePath 'powershell.exe' `
    -WorkingDirectory $backendDir `
    -ArgumentList @(
      '-NoExit',
      '-ExecutionPolicy',
      'Bypass',
      '-Command',
      $backendCommand
    ) `
    -RedirectStandardOutput $backendStdoutLog `
    -RedirectStandardError $backendStderrLog `
    -PassThru `
    -WindowStyle Hidden

  if (-not (Wait-ForPort -Port $Port -TimeoutSeconds 45)) {
    $backendStillRunning = Get-Process `
      -Id $backendProcess.Id `
      -ErrorAction SilentlyContinue

    if (-not $backendStillRunning) {
      throw "Backend process exited before port $Port opened. Check $backendStdoutLog and $backendStderrLog"
    }

    Write-Warning "Backend process is still running but port $Port is not open yet. It may still be warming up. Check $backendStdoutLog and $backendStderrLog if it stays this way."
    return [pscustomobject]@{
      Mode = 'process'
      ProcessId = $backendProcess.Id
      ScriptPath = $backendScript
      StdoutLogPath = $backendStdoutLog
      StderrLogPath = $backendStderrLog
      Status = 'starting'
    }
  }

  return [pscustomobject]@{
    Mode = 'process'
    ProcessId = $backendProcess.Id
    ScriptPath = $backendScript
    StdoutLogPath = $backendStdoutLog
    StderrLogPath = $backendStderrLog
    Status = 'ready'
  }
}

$mongoState = Start-MongoIfNeeded -Port $MongoPort
$backendState = Start-BackendIfNeeded -Port $BackendPort

$state = [pscustomobject]@{
  StartedAt = (Get-Date).ToString('o')
  BackendPort = $BackendPort
  MongoPort = $MongoPort
  MongoConnectionString = $mongoConnectionString
  Mongo = $mongoState
  Backend = $backendState
}

$state | ConvertTo-Json -Depth 6 | Set-Content -Path $stateFile

$backendStatus = if ($backendState.PSObject.Properties.Name -contains 'Status') {
  $backendState.Status
} else {
  'ready'
}

Write-Host ''
Write-Host 'Development services are ready.'
Write-Host "MongoDB:  mongodb://localhost:$MongoPort/down_the_aisle"
Write-Host "Backend:  http://127.0.0.1:$BackendPort ($backendStatus)"
Write-Host 'Android Studio: launch only the Flutter app.'
Write-Host "Stop later with: .\scripts\stop_android_studio_dev.ps1"
