$port = 8080

$mongoConnection = if ($env:MONGO_CONNECTION_STRING) {
  $env:MONGO_CONNECTION_STRING
} else {
  'mongodb://localhost:27017/down_the_aisle'
}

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

function Get-MongoPort {
  param(
    [Parameter(Mandatory = $true)]
    [string]$ConnectionString
  )

  if ($ConnectionString -match ':(\d+)(?:/|$)') {
    return [int]$Matches[1]
  }

  return 27017
}

$mongoPort = Get-MongoPort -ConnectionString $mongoConnection

if (-not (Test-PortListening -Port $mongoPort)) {
  Write-Error "MongoDB is not listening on port $mongoPort. Start MongoDB first, then rerun this script."
  exit 1
}

$env:MONGO_CONNECTION_STRING = $mongoConnection
$env:JWT_AUDIENCE = "http://0.0.0.0:$port/"
$env:JWT_ISSUER = "http://0.0.0.0:$port/"
$env:JWT_SECRET = 'dev_secret'
$env:CORS_URL = "http://0.0.0.0:$port/"

function Get-AdbPath {
  $adbCommand = Get-Command adb.exe -ErrorAction SilentlyContinue
  if ($adbCommand) {
    return $adbCommand.Source
  }

  $knownPaths = @(
    "$env:LOCALAPPDATA\Android\sdk\platform-tools\adb.exe",
    "$env:ANDROID_HOME\platform-tools\adb.exe",
    "$env:ANDROID_SDK_ROOT\platform-tools\adb.exe"
  ) | Where-Object { $_ -and (Test-Path $_) }

  return $knownPaths | Select-Object -First 1
}

function Enable-AdbReverse {
  param (
    [Parameter(Mandatory = $true)]
    [string]$AdbPath,

    [Parameter(Mandatory = $true)]
    [int]$Port
  )

  $deviceOutput = & $AdbPath devices
  if ($LASTEXITCODE -ne 0) {
    Write-Warning 'Unable to query connected Android devices with adb.'
    return
  }

  $deviceSerials = $deviceOutput |
    Select-Object -Skip 1 |
    Where-Object { $_ -match '\sdevice$' } |
    ForEach-Object { ($_ -split '\s+')[0] }

  if (-not $deviceSerials) {
    Write-Host "No Android devices detected. If you use a phone, connect it with USB debugging and rerun this script."
    return
  }

  foreach ($serial in $deviceSerials) {
    & $AdbPath -s $serial reverse "tcp:$Port" "tcp:$Port" | Out-Null
    if ($LASTEXITCODE -eq 0) {
      Write-Host "Enabled adb reverse for device $serial on tcp:$Port."
    } else {
      Write-Warning "Failed to enable adb reverse for device $serial on tcp:$Port."
    }
  }
}

$adbPath = Get-AdbPath
if ($adbPath) {
  Enable-AdbReverse -AdbPath $adbPath -Port $port
} else {
  Write-Host 'adb was not found. If you run the app on a real Android device, use your computer''s LAN IP or run adb reverse manually.'
}

Write-Host "Using MongoDB: $($env:MONGO_CONNECTION_STRING)"
Write-Host "Starting backend on http://0.0.0.0:$port"

& "$env:LOCALAPPDATA\Pub\Cache\bin\dart_frog.bat" dev --hostname 0.0.0.0 --port $port
