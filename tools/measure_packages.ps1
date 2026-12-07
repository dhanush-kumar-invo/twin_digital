param(
	[string]$Godot = "godot",
	[string]$ProjectPath = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
	[string]$PackageRoot = (Join-Path (Resolve-Path (Join-Path $PSScriptRoot "..")).Path "content")
)

$ErrorActionPreference = "Stop"
$ProjectRoot = (Resolve-Path $ProjectPath).Path
$Packages = Get-ChildItem -LiteralPath $PackageRoot -Directory | Where-Object {
	(Test-Path -LiteralPath (Join-Path $_.FullName "model.glb")) -and
	(Test-Path -LiteralPath (Join-Path $_.FullName "components.json"))
}
if ($Packages.Count -eq 0) { throw "No package folders found under $PackageRoot" }

& $Godot --headless --editor --path $ProjectRoot --quit
if ($LASTEXITCODE -ne 0) { throw "Headless Godot import failed with exit code $LASTEXITCODE" }

$Results = foreach ($Package in $Packages) {
	$GodotOutput = & $Godot --headless --path $ProjectRoot --script res://tools/measure_package.gd -- $Package.FullName 2>&1
	$GodotExitCode = $LASTEXITCODE
	$OutputText = $GodotOutput -join "`n"
	if ($GodotExitCode -ne 0) { throw "Measurement failed for $($Package.Name): $OutputText" }
	$MeasureLine = ($GodotOutput | Where-Object { ([string]$_).StartsWith("MEASURE_JSON:") } | Select-Object -Last 1)
	if (-not $MeasureLine) { throw "Godot did not emit measurement JSON for $($Package.Name). Output: $OutputText" }
	$Measurement = ([string]$MeasureLine).Substring("MEASURE_JSON:".Length) | ConvertFrom-Json
	[pscustomobject]@{
		Package = $Measurement.package
		Folder = $Package.Name
		LoadTimeMs = [Math]::Round([double]$Measurement.load_time_ms, 2)
		Triangles = [long]$Measurement.triangles
		DrawCalls = $Measurement.draw_calls
		DrawCallsNote = $Measurement.draw_calls_note
		GodotAllocatorMiB = [Math]::Round([double]$Measurement.godot_allocator_memory_bytes / 1MB, 2)
		GodotAllocatorDeltaMiB = [Math]::Round([double]$Measurement.godot_allocator_memory_delta_bytes / 1MB, 2)
		GodotAllocatorPeakMiB = [Math]::Round([double]$Measurement.godot_allocator_peak_memory_bytes / 1MB, 2)
		RawGodotMeasurement = $Measurement
	}
}

$Cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1 -ExpandProperty Name).Trim()
$System = Get-CimInstance Win32_ComputerSystem
$Os = Get-CimInstance Win32_OperatingSystem
$Gpu = (Get-CimInstance Win32_VideoController | ForEach-Object { $_.Name.Trim() }) -join "; "
$Machine = [pscustomobject]@{
	OS = "$($Os.Caption) (build $($Os.BuildNumber))"
	CPU = $Cpu
	LogicalProcessors = (Get-CimInstance Win32_Processor | Measure-Object -Property NumberOfLogicalProcessors -Sum).Sum
	RAM_GiB = [Math]::Round([double]$System.TotalPhysicalMemory / 1GB, 2)
	GPU = $Gpu
	RunMode = "Godot 4.7.2 headless"
	MemoryMetric = "Godot OS static allocator usage; not whole-process resident memory."
}

"MACHINE_JSON:$($Machine | ConvertTo-Json -Compress)"
$Results | Select-Object Package, LoadTimeMs, Triangles, DrawCalls, GodotAllocatorMiB, GodotAllocatorDeltaMiB, GodotAllocatorPeakMiB | Format-Table -AutoSize
"Draw calls: $($Results[0].DrawCallsNote)"
$Machine | Format-List
