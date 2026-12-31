# Builds the app and its widget, and installs them together for this user.
# Needs Developer Mode, as the package isn't signed, and the .NET 10 SDK.
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
Set-Location "$PSScriptRoot\.."

$arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'x64' }
$widget = 'windows\widget\TodoWidget.csproj'

flutter build windows --release
if ($LASTEXITCODE) { exit $LASTEXITCODE }
dotnet build $widget -c Release -p:Platform=$arch
if ($LASTEXITCODE) { exit $LASTEXITCODE }

# The widget runs on the Windows App Runtime, which NuGet has just downloaded.
$packages = dotnet msbuild $widget -getProperty:NuGetPackageRoot
$runtime = Get-Item "$packages\microsoft.windowsappsdk.runtime\*\tools\MSIX\win10-$arch\Microsoft.WindowsAppRuntime.2.msix" |
  Select-Object -Last 1
try { Add-AppxPackage $runtime } catch {
  # Fine if this or a newer version is there already.
  if (-not (Get-AppxPackage Microsoft.WindowsAppRuntime.2)) { throw }
}

$output = dotnet msbuild $widget -p:Configuration=Release -p:Platform=$arch -getProperty:OutDir
Add-AppxPackage -Register "windows\widget\$output\AppxManifest.xml" -ForceApplicationShutdown
Write-Host "Installed Todo. Press Win+W and choose + to add the widget."
