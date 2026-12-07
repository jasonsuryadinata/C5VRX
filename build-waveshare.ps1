# Build C5VRX for Waveshare ESP32-C5-Zero (4 MB).
# Run from an ESP-IDF 6.0.2 environment:
#   eim run "powershell -NoProfile -ExecutionPolicy Bypass -File build-waveshare.ps1" v6.0.2
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if (-not $env:IDF_PATH) { throw "IDF_PATH is not set. Activate ESP-IDF 6.0.2 first." }
$python = Join-Path $env:IDF_PYTHON_ENV_PATH "Scripts\python.exe"
$idfpy = Join-Path $env:IDF_PATH "tools\idf.py"
if (-not (Test-Path $python)) { throw "IDF python not found: $python" }

# One defaults file. A semicolon-separated SDKCONFIG_DEFAULTS list is dropped
# by CMake on this Windows setup, which silently keeps the stock 8 MB config.
$full = Join-Path $PSScriptRoot "sdkconfig.defaults.waveshare_full"
$lines = Get-Content (Join-Path $PSScriptRoot "sdkconfig.defaults") | ForEach-Object {
  if ($_ -match '^CONFIG_ESPTOOLPY_FLASHSIZE_8MB=') { 'CONFIG_ESPTOOLPY_FLASHSIZE_4MB=y' }
  elseif ($_ -match '^CONFIG_PARTITION_TABLE_CUSTOM_FILENAME=') { 'CONFIG_PARTITION_TABLE_CUSTOM_FILENAME="partitions_waveshare_4mb.csv"' }
  else { $_ }
}
Set-Content -Path $full -Value $lines -Encoding ascii
$env:SDKCONFIG_DEFAULTS = "sdkconfig.defaults.waveshare_full"

Remove-Item -Recurse -Force sdkconfig.waveshare, build-waveshare -ErrorAction SilentlyContinue
# Pass defaults as a CMake -D argument. The environment variable is not
# visible to cmake when idf.py is launched from the EIM shell.
$common = @(
  "-B", "build-waveshare",
  "-DSDKCONFIG=sdkconfig.waveshare",
  "-DSDKCONFIG_DEFAULTS=sdkconfig.defaults.waveshare_full"
)

Write-Host "==> set-target esp32c5" -ForegroundColor Cyan
& $python $idfpy @common set-target esp32c5
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$flash = Select-String -Path "sdkconfig.waveshare" -Pattern "^CONFIG_ESPTOOLPY_FLASHSIZE_4MB=y|^CONFIG_ESPTOOLPY_FLASHSIZE_8MB=y|^CONFIG_PARTITION_TABLE_CUSTOM_FILENAME="
$flash | ForEach-Object { Write-Host $_.Line }
if (-not ($flash.Line -contains 'CONFIG_ESPTOOLPY_FLASHSIZE_4MB=y')) {
  throw "sdkconfig.waveshare is not a 4 MB build"
}

Write-Host "==> build" -ForegroundColor Cyan
& $python $idfpy @common build
exit $LASTEXITCODE
