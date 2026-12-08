@echo off
setlocal
pushd "%~dp0" || exit /b 1
if /I "%~1"=="presenter" (
    start "" "VehicleTrainingViewer.exe" -- --presenter
) else (
    start "" "VehicleTrainingViewer.exe"
)
popd
