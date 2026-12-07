param(
    [string]$GodotPath = "C:\Users\Dhanush Kumar S\AppData\Local\Temp\vehicle-twin-godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe",
    [string]$OutputDirectory = "docs/evidence/screenshots"
)

$ErrorActionPreference = "Stop"
$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
if (-not (Test-Path -LiteralPath $GodotPath -PathType Leaf)) { throw "Godot executable not found: $GodotPath" }
$OutputPath = Join-Path $ProjectRoot $OutputDirectory
New-Item -ItemType Directory -Force -Path $OutputPath | Out-Null
$CommandLine = "`"$GodotPath`" --path `"$ProjectRoot`" --script res://tools/capture_screenshots.gd -- `"$OutputPath`""
Write-Output "COMMAND: $CommandLine"
& $GodotPath --path $ProjectRoot --script res://tools/capture_screenshots.gd -- $OutputPath 2>&1
exit $LASTEXITCODE
