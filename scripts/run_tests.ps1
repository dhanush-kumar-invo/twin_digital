param(
	[string]$Godot = "godot",
	[string]$ProjectPath = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

$ErrorActionPreference = "Stop"
$PrepareGut = Join-Path $PSScriptRoot "prepare_gut.ps1"

& $PrepareGut -ProjectPath $ProjectPath

# Keep Godot's editor cache and user:// files inside the ignored project cache.
$GodotDataRoot = Join-Path $ProjectPath ".godot/test-data"
$env:APPDATA = Join-Path $GodotDataRoot "roaming"
$env:LOCALAPPDATA = Join-Path $GodotDataRoot "local"
New-Item -ItemType Directory -Path $env:APPDATA, $env:LOCALAPPDATA -Force | Out-Null

& $Godot --headless --editor --path $ProjectPath --quit
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$GutOutput = & $Godot --headless --path $ProjectPath --script res://addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gexit 2>&1
$GutExitCode = $LASTEXITCODE
$GutOutput | Write-Output
if ($GutExitCode -ne 0) {
	exit $GutExitCode
}

$GutText = $GutOutput -join "`n"
if ($GutText -notmatch "Tests\s+[1-9][0-9]*" -or $GutText -notmatch "All tests passed!") {
	Write-Error "GUT did not report at least one passing test."
	exit 1
}

& $Godot --headless --path $ProjectPath --script res://tests/integration/start_button_transition.gd
if ($LASTEXITCODE -ne 0) {
	exit $LASTEXITCODE
}

& $Godot --headless --path $ProjectPath --script res://tests/integration/explode_transform_restore.gd
if ($LASTEXITCODE -ne 0) {
	exit $LASTEXITCODE
}
