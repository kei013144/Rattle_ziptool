# Removes what install.ps1 added.
$key = 'HKCU:\Software\Classes\SystemFileAssociations\.zip\shell\rzip'
if (Test-Path $key) { Remove-Item -Path $key -Recurse }
Write-Host 'Removed.'
