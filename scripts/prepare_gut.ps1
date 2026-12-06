param(
	[string]$ProjectPath = (Resolve-Path (Join-Path $PSScriptRoot "..\")).Path
)

$ErrorActionPreference = "Stop"
$GutSource = Join-Path $ProjectPath "vendor/Gut/addons/gut"
$GutDestination = Join-Path $ProjectPath "addons/gut"

if (-not (Test-Path -LiteralPath $GutSource)) {
	throw "GUT submodule source is missing at '$GutSource'. Initialize submodules with: git submodule update --init --recursive"
}

New-Item -ItemType Directory -Path $GutDestination -Force | Out-Null
Get-ChildItem -LiteralPath $GutSource -Force | Copy-Item -Destination $GutDestination -Recurse -Force
Write-Output "Prepared GUT from the pinned vendor/Gut submodule."
