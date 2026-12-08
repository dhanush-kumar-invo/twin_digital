# Fallback recording

**CONFIRMED:** Windows reports Xbox Game Bar version 7.326.11042.0. **UNKNOWN:** recording availability, status of any OBS installation elsewhere, capture controls and output settings. [Local checks](evidence/demo-night/recording-preflight.txt)

**CONFIRMED:** The windowed demo probe used a 1920 × 1080 Godot viewport. **UNKNOWN:** the resolution of a recording until checked on playback. [Viewport probe](evidence/demo-night/review-startup.txt)

## Windows Game Bar

1. **UNKNOWN.** In Windows Settings, open System → Display. Select the display hosting the demo and set Display resolution to 1920 × 1080 if offered. Open the demo in a 1920 × 1080 viewport and keep it in the foreground.
2. **UNKNOWN.** Open Settings → Gaming → Captures. Where offered, set Video frame rate to 30 fps and Video quality to High. Check whether the desired recording audio is enabled.
3. **UNKNOWN.** Press Win+G over the demo, open Capture and use the microphone toggle if narration is needed. Close the overlay and press Win+Alt+R to start. Press Win+Alt+R again to stop.
4. **UNKNOWN.** Open Videos\Captures. Play the short trial and inspect its file properties for 1920 × 1080 and the frame rate. Verify that UI text fits and that audio matches the intended setup before recording the full demo.

## OBS alternative

1. **UNKNOWN.** In Settings → Video set Base (Canvas) Resolution and Output (Scaled) Resolution to 1920 × 1080 and Common FPS Values to 30. Set Settings → Output → Recording to MKV and choose a writable Recording Path.
2. **UNKNOWN.** Add a Window Capture source, select the demo window and use Transform → Fit to Screen. Check the preview for black frames and cropping. Use the Audio Mixer to mute or enable the required sources.
3. **UNKNOWN.** Click Start Recording, record a short trial and click Stop Recording. Open the file and verify the resolution, framing and audio. For an MP4 copy use File → Remux Recordings.
