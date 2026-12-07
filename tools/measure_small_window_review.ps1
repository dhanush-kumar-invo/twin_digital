param(
	[string]$Godot = "godot",
	[string]$ProjectPath = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
	[int]$ClientWidth = 640,
	[int]$ClientHeight = 360
)

$ErrorActionPreference = "Stop"
$ProjectRoot = (Resolve-Path $ProjectPath).Path
$GodotCommand = Get-Command $Godot -ErrorAction Stop
$GodotPath = (Resolve-Path $GodotCommand.Source).Path
$PackagePath = (Resolve-Path (Join-Path $ProjectRoot "content/open-car")).Path
$MeasurementRoot = Join-Path $ProjectRoot ".godot/measurement"
New-Item -ItemType Directory -Path $MeasurementRoot -Force | Out-Null
$GodotDataRoot = Join-Path $ProjectRoot ".godot/test-data"
$env:APPDATA = Join-Path $GodotDataRoot "roaming"
$env:LOCALAPPDATA = Join-Path $GodotDataRoot "local"
New-Item -ItemType Directory -Path $env:APPDATA, $env:LOCALAPPDATA -Force | Out-Null
$StdoutPath = Join-Path $MeasurementRoot "review-amd-small-window.stdout.txt"
$StderrPath = Join-Path $MeasurementRoot "review-amd-small-window.stderr.txt"

Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class ReviewWindowApi {
    [StructLayout(LayoutKind.Sequential)] public struct Rect { public int Left; public int Top; public int Right; public int Bottom; }
    [DllImport("user32.dll", SetLastError=true)] public static extern bool GetWindowRect(IntPtr hWnd, out Rect rect);
    [DllImport("user32.dll", SetLastError=true)] public static extern bool GetClientRect(IntPtr hWnd, out Rect rect);
    [DllImport("user32.dll", SetLastError=true)] public static extern bool SetWindowPos(IntPtr hWnd, IntPtr after, int x, int y, int width, int height, uint flags);
}
"@

$RegistrySubKey = "Software\Microsoft\DirectX\UserGpuPreferences"
$RegistryValueName = $GodotPath
$RegistryRoot = [Microsoft.Win32.Registry]::CurrentUser
$RegistryKey = $RegistryRoot.OpenSubKey($RegistrySubKey, $true)
$RegistryKeyExisted = $null -ne $RegistryKey
if (-not $RegistryKeyExisted) { $RegistryKey = $RegistryRoot.CreateSubKey($RegistrySubKey) }
$PreviousPreferenceExists = $RegistryKey.GetValueNames() -contains $RegistryValueName
$PreviousPreference = $null
$PreviousValueKind = [Microsoft.Win32.RegistryValueKind]::String
if ($PreviousPreferenceExists) {
	$PreviousPreference = $RegistryKey.GetValue($RegistryValueName)
	$PreviousValueKind = $RegistryKey.GetValueKind($RegistryValueName)
}

$GodotArguments = @(
	"--disable-vsync",
	"--max-fps", "0",
	"--path", $ProjectRoot,
	"--script", "res://tools/measure_package.gd",
	"--", "--windowed", $PackagePath
)
$WindowSamples = [System.Collections.Generic.List[string]]::new()
$Process = $null

try {
	$RegistryKey.SetValue($RegistryValueName, "GpuPreference=1;", [Microsoft.Win32.RegistryValueKind]::String)
	"AMD_PREFERENCE: GpuPreference=1; for $GodotPath"
	"APPDATA: $env:APPDATA"
	"LOCALAPPDATA: $env:LOCALAPPDATA"
	"COMMAND: `"$GodotPath`" --disable-vsync --max-fps 0 --path `"$ProjectRoot`" --script res://tools/measure_package.gd -- --windowed `"$PackagePath`""
	$Process = Start-Process -FilePath $GodotPath -ArgumentList $GodotArguments -RedirectStandardOutput $StdoutPath -RedirectStandardError $StderrPath -PassThru
	$Deadline = [DateTime]::UtcNow.AddSeconds(20)
	$WindowHandle = [IntPtr]::Zero
	while ([DateTime]::UtcNow -lt $Deadline -and $WindowHandle -eq [IntPtr]::Zero -and -not $Process.HasExited) {
		Start-Sleep -Milliseconds 100
		$Process.Refresh()
		$WindowHandle = $Process.MainWindowHandle
	}
	if ($WindowHandle -eq [IntPtr]::Zero) { throw "Godot window handle did not appear; pid=$($Process.Id), exited=$($Process.HasExited)" }
	$SizeDeadline = [DateTime]::UtcNow.AddSeconds(8)
	$GodotInitialSizeObserved = $false
	$InitialClientRect = [ReviewWindowApi+Rect]::new()
	while ([DateTime]::UtcNow -lt $SizeDeadline -and -not $Process.HasExited) {
		if ([ReviewWindowApi]::GetClientRect($WindowHandle, [ref]$InitialClientRect)) {
			$ObservedWidth = $InitialClientRect.Right - $InitialClientRect.Left
			$ObservedHeight = $InitialClientRect.Bottom - $InitialClientRect.Top
			if ($ObservedWidth -gt ($ClientWidth + 100) -and $ObservedHeight -gt ($ClientHeight + 100)) {
				$GodotInitialSizeObserved = $true
				break
			}
		}
		Start-Sleep -Milliseconds 50
		$Process.Refresh()
	}
	if (-not $GodotInitialSizeObserved) { throw "Godot's initial large window size was not observed before timeout; last client size ${ObservedWidth}x${ObservedHeight}." }
	$OuterRect = [ReviewWindowApi+Rect]::new()
	$ClientRect = [ReviewWindowApi+Rect]::new()
	if (-not [ReviewWindowApi]::GetWindowRect($WindowHandle, [ref]$OuterRect)) { throw "GetWindowRect failed (Win32 $([Runtime.InteropServices.Marshal]::GetLastWin32Error()))." }
	if (-not [ReviewWindowApi]::GetClientRect($WindowHandle, [ref]$ClientRect)) { throw "GetClientRect failed (Win32 $([Runtime.InteropServices.Marshal]::GetLastWin32Error()))." }
	$FrameWidth = ($OuterRect.Right - $OuterRect.Left) - ($ClientRect.Right - $ClientRect.Left)
	$FrameHeight = ($OuterRect.Bottom - $OuterRect.Top) - ($ClientRect.Bottom - $ClientRect.Top)
	$OuterWidth = $ClientWidth + $FrameWidth
	$OuterHeight = $ClientHeight + $FrameHeight
	$Flags = [uint32](0x0002 -bor 0x0004)
	if (-not [ReviewWindowApi]::SetWindowPos($WindowHandle, [IntPtr]::Zero, 0, 0, $OuterWidth, $OuterHeight, $Flags)) { throw "SetWindowPos failed (Win32 $([Runtime.InteropServices.Marshal]::GetLastWin32Error()))." }
	$InitialClientRect = [ReviewWindowApi+Rect]::new()
	if (-not [ReviewWindowApi]::GetClientRect($WindowHandle, [ref]$InitialClientRect)) { throw "GetClientRect after resize failed (Win32 $([Runtime.InteropServices.Marshal]::GetLastWin32Error()))." }
	$InitialClientWidth = $InitialClientRect.Right - $InitialClientRect.Left
	$InitialClientHeight = $InitialClientRect.Bottom - $InitialClientRect.Top
	if ($InitialClientWidth -ne $ClientWidth -or $InitialClientHeight -ne $ClientHeight) { throw "Requested client size ${ClientWidth}x${ClientHeight}, but observed ${InitialClientWidth}x${InitialClientHeight}." }
	$Clock = [System.Diagnostics.Stopwatch]::StartNew()
	$WindowSamples.Add("elapsed_ms=$([int]$Clock.ElapsedMilliseconds) client=${InitialClientWidth}x${InitialClientHeight}")
	while (-not $Process.HasExited) {
		$null = $Process.WaitForExit(500)
		$Process.Refresh()
		if (-not $Process.HasExited) {
			$CurrentRect = [ReviewWindowApi+Rect]::new()
			if ([ReviewWindowApi]::GetClientRect($WindowHandle, [ref]$CurrentRect)) {
				$WindowSamples.Add("elapsed_ms=$([int]$Clock.ElapsedMilliseconds) client=$($CurrentRect.Right - $CurrentRect.Left)x$($CurrentRect.Bottom - $CurrentRect.Top)")
			}
		}
	}
	$Process.WaitForExit()
	"GODOT_PID: $($Process.Id)"
	"CLIENT_TARGET: ${ClientWidth}x${ClientHeight}"
	"INITIAL_CLIENT_SIZE: ${InitialClientWidth}x${InitialClientHeight}"
	"WINDOW_SIZE_SAMPLES:"
	$WindowSamples
	"GODOT_EXIT_CODE: $($Process.ExitCode)"
	"GODOT_STDOUT:"
	$Stdout = if (Test-Path $StdoutPath) { Get-Content -LiteralPath $StdoutPath } else { @() }
	$Stdout
	"GODOT_STDERR:"
	$Stderr = if (Test-Path $StderrPath) { Get-Content -LiteralPath $StderrPath } else { @() }
	$Stderr
	$Combined = ($Stdout + $Stderr) -join "`n"
	if ($Process.ExitCode -ne 0) { throw "Godot exited with code $($Process.ExitCode)." }
	if ($Combined -notmatch '"video_adapter_name":"AMD Radeon\(TM\) Graphics"') { throw "Godot output did not confirm AMD Radeon(TM) Graphics." }
	if ($Combined -notmatch '"vsync_mode":0') { throw "Godot output did not confirm VSync mode 0." }
	if ($Combined -notmatch '"engine_max_fps":0') { throw "Godot output did not confirm unlimited engine max FPS." }
}
finally {
	if ($Process -and -not $Process.HasExited) { Stop-Process -Id $Process.Id -Force -ErrorAction SilentlyContinue }
	if ($PreviousPreferenceExists) {
		$RegistryKey.SetValue($RegistryValueName, $PreviousPreference, $PreviousValueKind)
	} else {
		$RegistryKey.DeleteValue($RegistryValueName, $false)
	}
	$RegistryKey.Dispose()
	if (-not $RegistryKeyExisted) { $RegistryRoot.DeleteSubKey($RegistrySubKey, $false) }
	"GPU_PREFERENCE_RESTORED: $PreviousPreferenceExists"
}
