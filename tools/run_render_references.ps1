param(
    [Parameter(Mandatory)][string]$Godot,
    [ValidateSet("probe", "all")][string]$Mode = "all"
)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$output = "C:\dev\twin-video-output\references"
New-Item -ItemType Directory -Path $output -Force | Out-Null
& $Godot --path $root --resolution 1920x1080 --script res://tools/render_references.gd -- $output $Mode
exit $LASTEXITCODE
