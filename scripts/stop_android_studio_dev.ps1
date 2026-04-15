$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$stateFile = Join-Path $repoRoot '.dev\android-studio-dev.json'

if (-not (Test-Path $stateFile)) {
  Write-Host 'No tracked dev session was found.'
  exit 0
}

$state = Get-Content $stateFile | ConvertFrom-Json

function Stop-TrackedProcess {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Name,

    [Parameter()]
    [int]$ProcessId = 0
  )

  if ($ProcessId -le 0) {
    return
  }

  $process = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
  if (-not $process) {
    Write-Host "$Name process #$ProcessId is already stopped."
    return
  }

  $taskkillOutput = taskkill /PID $ProcessId /F /T 2>&1
  if ($LASTEXITCODE -eq 0) {
    Write-Host "Stopped $Name process tree #$ProcessId."
    return
  }

  Stop-Process -Id $ProcessId -Force
  Write-Host "Stopped $Name process #$ProcessId."
}

Stop-TrackedProcess -Name 'backend' -ProcessId ([int]$state.Backend.ProcessId)

if ($state.Mongo.Mode -eq 'process') {
  $mongoProcessId = [int]$state.Mongo.ProcessId

  try {
    Stop-TrackedProcess -Name 'MongoDB' -ProcessId $mongoProcessId
  } catch {
    Write-Warning "Could not stop MongoDB process #$mongoProcessId automatically. Stop it manually if it is still running."
    $mongoProcess = Get-Process -Id $mongoProcessId -ErrorAction SilentlyContinue
    if ($mongoProcess) {
      Write-Warning "MongoDB process #$mongoProcessId is still running."
    }
  }
}

if ($state.Mongo.Mode -eq 'service' -and $state.Mongo.StartedByScript) {
  $serviceName = [string]$state.Mongo.Name
  $service = Get-Service -Name $serviceName -ErrorAction SilentlyContinue
  if ($service -and $service.Status -eq 'Running') {
    Stop-Service -Name $serviceName
    Write-Host "Stopped MongoDB service '$serviceName'."
  }
}

Remove-Item $stateFile -Force
Write-Host 'Development services stopped.'
