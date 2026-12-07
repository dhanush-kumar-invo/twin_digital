param(
	[string]$Godot = "godot",
	[string]$ProjectPath = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

$ErrorActionPreference = "Stop"
$ProjectRoot = (Resolve-Path $ProjectPath).Path
$PackagePath = (Resolve-Path (Join-Path $ProjectRoot "content/open-car")).Path

$GodotCommand = Get-Command $Godot -ErrorAction Stop
$GodotPath = $GodotCommand.Source
$MeasurementTemp = Join-Path $ProjectRoot ".godot/measurement"
New-Item -ItemType Directory -Path $MeasurementTemp -Force | Out-Null
$StdoutPath = Join-Path $MeasurementTemp "open-car.stdout.txt"
$StderrPath = Join-Path $MeasurementTemp "open-car.stderr.txt"
$GodotArguments = @(
	"--disable-vsync",
	"--max-fps", "0",
	"--path", $ProjectRoot,
	"--script", "res://tools/measure_package.gd",
	"--", "--windowed", $PackagePath
)
$GodotProcess = Start-Process -FilePath $GodotPath -ArgumentList $GodotArguments -RedirectStandardOutput $StdoutPath -RedirectStandardError $StderrPath -Wait -PassThru
$GodotExitCode = $GodotProcess.ExitCode
$GodotOutput = @(Get-Content -LiteralPath $StdoutPath) + @(Get-Content -LiteralPath $StderrPath)
$OutputText = $GodotOutput -join "`n"
if ($GodotExitCode -ne 0) { throw "Windowed measurement failed: $OutputText" }
$MeasureLine = ($GodotOutput | Where-Object { ([string]$_).StartsWith("MEASURE_JSON:") } | Select-Object -Last 1)
if (-not $MeasureLine) { throw "Godot did not emit measurement JSON. Output: $OutputText" }
$Measurement = ([string]$MeasureLine).Substring("MEASURE_JSON:".Length) | ConvertFrom-Json

$Cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1 -ExpandProperty Name).Trim()
$System = Get-CimInstance Win32_ComputerSystem
$Os = Get-CimInstance Win32_OperatingSystem
$Gpu = (Get-CimInstance Win32_VideoController | ForEach-Object { $_.Name.Trim() }) -join "; "
$Machine = [pscustomobject]@{
	OS = "$($Os.Caption) (build $($Os.BuildNumber))"
	System = "$($System.Manufacturer) $($System.Model)"
	CPU = $Cpu
	LogicalProcessors = (Get-CimInstance Win32_Processor | Measure-Object -Property NumberOfLogicalProcessors -Sum).Sum
	RAM_GiB = [Math]::Round([double]$System.TotalPhysicalMemory / 1GB, 2)
	GPUsReportedByWindows = $Gpu
	Godot = "4.7.2"
	RunMode = $Measurement.display_server
	Renderer = $Measurement.renderer
	RenderingDriver = $Measurement.rendering_driver
}

"MACHINE_JSON:$($Machine | ConvertTo-Json -Compress)"
"MEASUREMENT_JSON:$($Measurement | ConvertTo-Json -Compress -Depth 8)"
"Package: $($Measurement.package)"
"Triangles: $($Measurement.triangles)"
"Renderer: $($Measurement.renderer); driver: $($Measurement.rendering_driver); display: $($Measurement.display_server)"
"GPU adapter: $($Measurement.video_adapter_name); vendor: $($Measurement.video_adapter_vendor); API: $($Measurement.video_adapter_api_version)"
"Draw-call and primitive counts are per-frame rendering performance monitor samples."
"Godot memory monitor/static allocator: $([Math]::Round([double]$Measurement.godot_memory_monitor_bytes / 1MB, 2)) MiB; whole-process RSS is not exposed by the captured Godot monitor."

foreach ($Phase in @("idle", "orbiting")) {
	$Metrics = $Measurement.frame_metrics.$Phase
	[pscustomobject]@{
		Phase = $Phase
		DurationSeconds = $Metrics.seconds
		Samples = $Metrics.samples
		FrameIntervalAverageMs = [Math]::Round([double]$Metrics.frame_interval_ms.average, 3)
		FrameIntervalP95Ms = [Math]::Round([double]$Metrics.frame_interval_ms.p95, 3)
		FrameIntervalMaximumMs = [Math]::Round([double]$Metrics.frame_interval_ms.maximum, 3)
		EngineProcessAverageMs = [Math]::Round([double]$Metrics.engine_process_ms.average, 3)
		DrawCallsAverage = [Math]::Round([double]$Metrics.draw_calls.average, 2)
		DrawCallsP95 = [Math]::Round([double]$Metrics.draw_calls.p95, 2)
		PrimitivesAverage = [Math]::Round([double]$Metrics.primitives.average, 2)
		PrimitivesP95 = [Math]::Round([double]$Metrics.primitives.p95, 2)
		GodotStaticMemoryAverageMiB = [Math]::Round([double]$Metrics.godot_static_memory_bytes.average / 1MB, 2)
		GodotStaticMemoryMaximumMiB = [Math]::Round([double]$Metrics.godot_static_memory_bytes.maximum / 1MB, 2)
	} | Format-List
}
$Machine | Format-List
"Godot process exit code: $GodotExitCode"
"VSync mode: $($Measurement.vsync_mode) (0 = disabled); Engine maximum FPS: $($Measurement.engine_max_fps) (0 = unlimited)"
