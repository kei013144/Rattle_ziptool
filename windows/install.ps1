# Adds "Extract with rzip (Rattle)" to the right-click menu of .zip files, for the current user only.
$key = 'HKCU:\Software\Classes\SystemFileAssociations\.zip\shell\rzip'
$script = Join-Path $PSScriptRoot 'extract.ps1'
New-Item -Path "$key\command" -Force | Out-Null
Set-ItemProperty -Path $key -Name '(default)' -Value 'Extract with rzip (Rattle)'
Set-ItemProperty -Path "$key\command" -Name '(default)' -Value "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$script`" `"%1`""
Write-Host 'Added. On Windows 11, it is under "Show more options".'
