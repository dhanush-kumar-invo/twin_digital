param(
    [Parameter(Mandatory=$true)][string]$Godot,
    [string]$Resolution = "1920x1080",
    [string]$Output = "res://docs/evidence/screenshots"
)
& $Godot --path . --script res://tools/capture_main_menu.gd -- $Resolution $Output
exit $LASTEXITCODE
