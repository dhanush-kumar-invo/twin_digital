# Quest 2 test script

Every check below is **UNVERIFIED** on a headset.

1. **UNVERIFIED.** Start Meta Horizon Link on Windows, connect the Quest 2 over USB and enter the PC Link environment. Confirm that the Meta runtime is active in the PC app.
2. **UNVERIFIED.** In PowerShell, run the following from the VR spike checkout. Substitute your Godot 4.7.2 Windows console path if needed. The existing content/open-car folder should travel with the project or sit beside an exported executable.

   ```powershell
   $godot = (Get-ChildItem "$env:TEMP/vehicle-twin-godot-4.7.2" -Filter '*_console.exe').FullName
   & $godot --path . -- --vr
   ```

3. **UNVERIFIED.** Record whether the console shows VR_SESSION_BEGUN and VR_SESSION_FOCUSSED, or copy the fallback text and OpenXR errors. Look left and right with the headset. Check that the model and panel stay in the room and the app does not move your view.
4. **UNVERIFIED.** Point the right-hand ray at Experience and press the trigger. Then point at a visible part and press again. Report whether the part highlights and the panel shows a readable name, ID and “No approved data” where applicable. Try another part.
5. **UNVERIFIED.** Point at Tutorial, open an available sample lesson and advance a step. Report whether the target highlights and the pointer appears without moving the view. Try Start hands on. Report whether you are back in Experience with the same car.
6. **UNVERIFIED.** Report frame feel (smooth or stuttery), text legibility, missed clicks, any discomfort, and the exact error text or step where the test stopped. Stop the session if it causes discomfort.
