$mongoConnection = if ($env:MONGO_CONNECTION_STRING) {
  $env:MONGO_CONNECTION_STRING
} else {
  'mongodb://localhost:27017/down_the_aisle'
}

if (-not (Get-NetTCPConnection -LocalPort 27017 -State Listen -ErrorAction SilentlyContinue)) {
  Write-Error 'MongoDB is not listening on port 27017. Start MongoDB first, then rerun this script.'
  exit 1
}

$env:MONGO_CONNECTION_STRING = $mongoConnection
$env:JWT_AUDIENCE = 'http://0.0.0.0:8080/'
$env:JWT_ISSUER = 'http://0.0.0.0:8080/'
$env:JWT_SECRET = 'dev_secret'
$env:CORS_URL = 'http://0.0.0.0:8080/'

Write-Host "Using MongoDB: $($env:MONGO_CONNECTION_STRING)"
Write-Host 'Starting backend on http://0.0.0.0:8080'

& "$env:LOCALAPPDATA\Pub\Cache\bin\dart_frog.bat" dev --hostname 0.0.0.0 --port 8080
