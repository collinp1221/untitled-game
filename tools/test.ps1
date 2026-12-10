# Runs the headless test suite. Exit code 1 on failure.
#   ./tools/test.ps1                 all tests
#   ./tools/test.ps1 -Filter stat    tests whose path contains "stat"
#   ./tools/test.ps1 -Import         rebuild the import / class cache first
param(
    [string]$Filter = '',
    [switch]$Import
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$godot = Join-Path $PSScriptRoot 'godot.ps1'
$game = Join-Path $root 'game'

if ($Import -or -not (Test-Path (Join-Path $game '.godot'))) {
    & $godot --headless --path $game --import
}

$godotArgs = @('--headless', '--path', $game, '-s', 'res://tests/run_tests.gd')
if ($Filter) { $godotArgs += @('--', "--filter=$Filter") }
& $godot @godotArgs
exit $LASTEXITCODE
