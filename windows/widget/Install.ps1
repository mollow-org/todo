# Installs Todo and its widget from this folder, for this user. Keep the folder,
# as the app runs from it. Needs Developer Mode, as the app isn't signed.
$ErrorActionPreference = 'Stop'

# The widget runs on the Windows App Runtime.
try { Add-AppxPackage "$PSScriptRoot\Microsoft.WindowsAppRuntime.2.msix" } catch {
  # Fine if this or a newer version is there already.
  if (-not (Get-AppxPackage Microsoft.WindowsAppRuntime.2)) { throw }
}

# Windows won't replace a build with another of the same version. This keeps the todos.
Get-AppxPackage org.mollow.todo | ForEach-Object {
  Remove-AppxPackage $_.PackageFullName -PreserveApplicationData
}
Add-AppxPackage -Register "$PSScriptRoot\AppxManifest.xml"
Write-Host 'Installed Todo. Press Win+W and choose + to add the widget.'
