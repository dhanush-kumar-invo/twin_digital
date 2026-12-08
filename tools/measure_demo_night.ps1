param([Parameter(Mandatory)][string]$Godot)
$ErrorActionPreference='Stop'
$dir='docs/evidence/demo-night'
$exe=$Godot -replace '_console\.exe$','.exe'
$key=[Microsoft.Win32.Registry]::CurrentUser.CreateSubKey('Software\Microsoft\DirectX\UserGpuPreferences')
$prior=$key.GetValue($exe,$null)
$priorKind=if($null -ne $prior){$key.GetValueKind($exe)}
'COMMAND: Get-CimInstance Win32_Processor, Win32_ComputerSystem, Win32_OperatingSystem and Win32_VideoController (separately)' | Set-Content "$dir/machine.txt"
Get-CimInstance Win32_Processor | Select-Object Name,NumberOfLogicalProcessors | Out-File "$dir/machine.txt" -Append
Get-CimInstance Win32_ComputerSystem | Select-Object Manufacturer,Model,TotalPhysicalMemory | Out-File "$dir/machine.txt" -Append
Get-CimInstance Win32_OperatingSystem | Select-Object Caption,BuildNumber | Out-File "$dir/machine.txt" -Append
Get-CimInstance Win32_VideoController | Select-Object Name,DriverVersion | Out-File "$dir/machine.txt" -Append
try {
 foreach($package in 'open-car','demo-car','test-assembly'){
  foreach($gpu in @(@('nvidia',2),@('amd',1))){
   $value="GpuPreference=$($gpu[1]);"
   $key.SetValue($exe,$value,[Microsoft.Win32.RegistryValueKind]::String)
   foreach($sync in 'on','off'){
    $log="$dir/perf-$package-$($gpu[0])-$sync.txt"
    $options=@('--path','.','--resolution','1920x1080','--max-fps','0')
    if($sync -eq 'off'){$options+='--disable-vsync'}
    $options+=@('--script','res://tools/measure_package.gd','--','--windowed',"content/$package",'--keep-resolution')
    "COMMAND: Set HKCU\Software\Microsoft\DirectX\UserGpuPreferences value '$exe' to '$value'; & '$Godot' $($options -join ' ')" | Set-Content $log
    & $Godot @options *>> $log
    "EXIT=$LASTEXITCODE" >> $log
    Get-Content $log | Select-Object -First 4
   }
  }
 }
} finally {
 if($null -eq $prior){$key.DeleteValue($exe,$false)}
 else{$key.SetValue($exe,$prior,$priorKind)}
 "RESTORED_REGISTRY_VALUE=$($key.GetValue($exe,$null) -eq $prior)" | Set-Content "$dir/perf-registry-restore.txt"
 $key.Dispose()
}
