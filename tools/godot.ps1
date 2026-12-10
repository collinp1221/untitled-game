# Runs the Godot console executable with the given arguments, forwarded as-is.
# Finds Godot from $env:GODOT, then `godot` on PATH, then the winget install folder.
#   ./tools/godot.ps1 --path game -e
$ErrorActionPreference = 'Stop'

function Find-Godot {
    if ($env:GODOT -and (Test-Path $env:GODOT)) { return $env:GODOT }
    foreach ($name in 'godot_console', 'godot') {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue
        if ($cmd) { return $cmd.Source }
    }
    $pkgs = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages'
    if (Test-Path $pkgs) {
        $exe = Get-ChildItem $pkgs -Directory -Filter 'GodotEngine.GodotEngine*' |
            ForEach-Object { Get-ChildItem $_.FullName -Recurse -Filter 'Godot_v4*_console.exe' } |
            Sort-Object Name -Descending | Select-Object -First 1
        if ($exe) { return $exe.FullName }
    }
    throw 'Godot not found. Install it (winget install GodotEngine.GodotEngine) or set $env:GODOT to the exe path.'
}

$godot = Find-Godot
# Godot writes warnings to stderr. Don't let PowerShell treat them as fatal.
$ErrorActionPreference = 'Continue'
& $godot @args
exit $LASTEXITCODE
