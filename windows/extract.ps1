# Runs by right-clicking a .zip file. It unpacks the file into a new folder beside it, with rzip in WSL.
param([Parameter(Mandatory)][string]$Zip)

[Console]::OutputEncoding = [Text.Encoding]::UTF8
$Zip = (Get-Item -LiteralPath $Zip).FullName
$base = Join-Path (Split-Path -Parent $Zip) ([IO.Path]::GetFileNameWithoutExtension($Zip))

# rzip overwrites files, so never reuse a folder.
$out = $base
for ($n = 2; Test-Path -LiteralPath $out; $n++) { $out = "$base ($n)" }

$wslHome = wsl.exe --exec printenv HOME
$wslZip = wsl.exe --exec wslpath -a -u $Zip
$wslOut = wsl.exe --exec wslpath -a -u (Split-Path -Parent $out)
$wslOut = $wslOut.TrimEnd('/') + '/' + (Split-Path -Leaf $out)

Write-Host "rzip x $wslZip`n"
wsl.exe --exec "$wslHome/.local/bin/rzip" x $wslZip $wslOut
Write-Host "`nexit status: $LASTEXITCODE"
Read-Host 'Press Enter to close'
