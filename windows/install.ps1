# Builds the app and its widget, and installs them together for this user.
# Needs Developer Mode, as the app isn't signed, and the .NET 10 SDK.
$ErrorActionPreference = 'Stop'
Set-Location "$PSScriptRoot\.."

$arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'x64' }

flutter build windows --release
if ($LASTEXITCODE) { exit $LASTEXITCODE }
dotnet build windows\widget -c Release -p:Platform=$arch -o build\windows\Todo
if ($LASTEXITCODE) { exit $LASTEXITCODE }

build\windows\Todo\Install.ps1
