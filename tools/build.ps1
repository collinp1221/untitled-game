# Builds a playable Windows zip in builds/: UntitledGame.exe + UntitledGame.pck.
#   ./tools/build.ps1
# No export templates needed: the game data is exported as a .pck, and the stock
# Godot exe is shipped next to it under the same name. Godot loads an adjacent
# <exe-name>.pck at startup and runs it as the game.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$out = Join-Path $root 'builds\UntitledGame'
$zip = Join-Path $root 'builds\UntitledGame-windows.zip'

# The GUI exe (not _console) so players don't get a console window.
$console = & {
    if ($env:GODOT -and (Test-Path $env:GODOT)) { return $env:GODOT }
    $pkgs = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages'
    Get-ChildItem $pkgs -Directory -Filter 'GodotEngine.GodotEngine*' |
        ForEach-Object { Get-ChildItem $_.FullName -Recurse -Filter 'Godot_v4*_console.exe' } |
        Sort-Object Name -Descending | Select-Object -First 1 -ExpandProperty FullName
}
if (-not $console) { throw 'Godot not found (see tools/godot.ps1).' }
$gui = $console -replace '_console\.exe$', '.exe'
if (-not (Test-Path $gui)) { throw "GUI Godot exe not found next to $console" }

if (Test-Path $out) { Remove-Item $out -Recurse -Force }
New-Item -ItemType Directory -Force $out | Out-Null

& (Join-Path $PSScriptRoot 'godot.ps1') --headless --path (Join-Path $root 'game') --export-pack 'Windows Desktop' (Join-Path $out 'UntitledGame.pck')
if ($LASTEXITCODE -ne 0 -or -not (Test-Path (Join-Path $out 'UntitledGame.pck'))) { throw 'Export failed.' }

Copy-Item $gui (Join-Path $out 'UntitledGame.exe')
@"
Untitled Game: early build
Run UntitledGame.exe (keep UntitledGame.pck next to it).
Windows may warn about an unrecognized app: More info > Run anyway.
Saves go to %APPDATA%\Godot\app_userdata\Untitled Game.
"@ | Out-File (Join-Path $out 'README.txt') -Encoding utf8

if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path $out -DestinationPath $zip
"Built $zip ($([math]::Round((Get-Item $zip).Length / 1MB)) MB)"
