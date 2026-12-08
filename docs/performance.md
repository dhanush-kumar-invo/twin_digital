# Open-car performance measurements

Measured 2026-12-07 with Godot 4.7.2 on the development machine described below. The windowed harness loaded `content/open-car`, then sampled 10 seconds idle and 10 seconds of scripted camera orbit at 0.5 radians per second in a 1600 × 900 window. It renders the package model with a camera and directional light; it does not instantiate the viewer UI.

## Measurement conditions

The project's `gl_compatibility` renderer and `opengl3` driver were used for both GPU runs. VSync and the frame cap were disabled with Godot command-line options confirmed in `docs/evidence/phase0-godot-help.txt`:

```text
--disable-vsync --max-fps 0
```

Godot's help says `--disable-vsync` forces VSync off despite project settings, except when the graphics driver enforces VSync; `--max-fps 0` means unlimited. The measurement JSON reported `vsync_mode: 0` and `engine_max_fps: 0` for both runs. This confirms Godot-side VSync and frame caps were disabled; driver-level VSync enforcement was not separately inspected.

GPU selection used the Windows per-application graphics preference for the standard Godot executable at `C:\Users\Dhanush Kumar S\AppData\Local\Temp\vehicle-twin-godot-4.7.2\Godot_v4.7.2-stable_win64.exe`, stored under `HKCU\Software\Microsoft\DirectX\UserGpuPreferences`. The NVIDIA run used `GpuPreference=2;` (High performance); the AMD run used `GpuPreference=1;` (Power saving). Each temporary value was removed after its run. The Godot startup output confirmed the active OpenGL adapter in each case:

- NVIDIA: `OpenGL API 3.3.0 NVIDIA 546.30 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3060 Laptop GPU`
- AMD: `OpenGL API 3.3.0 Core Profile Context 22.20.44.221025 - Compatibility - Using Device: ATI Technologies Inc. - AMD Radeon(TM) Graphics`

The commands passed to Godot were:

```text
Godot_v4.7.2-stable_win64.exe --disable-vsync --max-fps 0 --path C:\dev\vehicle-twin --script res://tools/measure_package.gd -- --windowed C:\dev\vehicle-twin\content\open-car
```

The exact Windows preference commands, process output, and measurement JSON are in `docs/evidence/phase1-nvidia-run.txt` and `docs/evidence/phase1-amd-run.txt`.

## Results

Frame interval is wall time between `SceneTree.process_frame` callbacks. Draw calls and primitives are sampled from Godot's per-frame rendering monitors. Memory columns are Godot static allocator monitor values in bytes; they are not whole-process RSS.

| GPU | Phase | Samples | Frame interval avg (ms) | p95 (ms) | max (ms) | `TIME_PROCESS` avg (ms; unreliable) | Draw calls avg | Primitives avg | Static memory avg (bytes) | Static memory max (bytes) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| NVIDIA GeForce RTX 3060 Laptop GPU | Idle | 7,277 | 1.37436635976363 | 1.578 | 14.771 | 4.47473904081338 | 249 | 115,107 | 42029261.7270853 | 42461092.0 |
| NVIDIA GeForce RTX 3060 Laptop GPU | Orbiting | 7,211 | 1.38685924282346 | 1.606 | 4.919 | 3.01622798502239 | 249 | 115,107 | 42029801.4677576 | 42465584.0 |
| AMD Radeon(TM) Graphics | Idle | 8,688 | 1.15113489871087 | 1.623 | 5.082 | 4.53893680939194 | 249 | 115,107 | 43333129.9410681 | 44146996.0 |
| AMD Radeon(TM) Graphics | Orbiting | 8,020 | 1.24694089775561 | 1.773 | 3.13 | 2.9187208229425 | 249 | 115,107 | 43274144.0798005 | 43665968.0 |

Both runs counted 115,107 triangles. Windowed package load time was 1640.359 ms on NVIDIA and 1509.944 ms on AMD. Godot allocator usage after load was 39,289,340 bytes on NVIDIA and 40,489,724 bytes on AMD; the reported allocator peaks were 126,033,800 bytes and 127,234,184 bytes respectively. The final Godot static memory monitor values were 42,469,436 bytes on NVIDIA and 43,669,928 bytes on AMD. Whole-process RSS/private bytes were not captured.

## Engine process-time discrepancy

The `TIME_PROCESS` monitor averages in the table exceed the separately measured callback intervals. The harness samples `Performance.TIME_PROCESS` after each `SceneTree.process_frame` signal and measures callback intervals separately. I repeated the comparison with VSync disabled and no frame cap on both GPUs. The discrepancy remains; I could not determine its cause. **UNKNOWN; treat every `TIME_PROCESS` value above as unreliable and do not use it as a frame-time result.** The callback interval measurements are reported separately as observed wall-clock intervals.

## Review measurement: smaller AMD window

Measured 2026-12-07 with the same open-car windowed harness, Godot 4.7.2 OpenGL Compatibility renderer, AMD Radeon(TM) Graphics, `--disable-vsync`, and `--max-fps 0`. The prior AMD run requested a 1600 × 900 window. The review run forced and repeatedly confirmed a 640 × 360 Windows client area during both sampling phases. The first sizing attempt is retained in `docs/evidence/review-amd-small-window-attempt1.txt`; it resized too early and Godot subsequently changed the client area to 1066 × 600, so it is excluded from this comparison. The corrected run and its confirmed size samples are in `docs/evidence/review-amd-small-window.txt`.

| GPU | Window condition | Idle average frame interval (ms) | Orbit average frame interval (ms) | VSync mode | Engine max FPS |
|---|---|---:|---:|---:|---:|
| AMD Radeon(TM) Graphics | Prior run, harness requested 1600 × 900 | 1.15113489871087 | 1.24694089775561 | 0 | 0 |
| AMD Radeon(TM) Graphics | Review run, confirmed 640 × 360 client area | 0.656181233595799 | 0.676445955086581 | 0 | 0 |

Observed average frame intervals were lower in the 640 × 360 review run during both idle and orbit. This is one run at each size on this machine; it does not establish performance on other hardware. Both raw JSON results are in the evidence files linked above.

## Machine

- OS: Microsoft Windows 11 Home Single Language, build 26200
- System: LENOVO 82JU
- CPU: AMD Ryzen 7 5800H with Radeon Graphics; 16 logical processors
- Installed memory: 13.86 GiB
- NVIDIA GPU driver: 31.0.15.4630
- AMD GPU driver: 31.0.12044.3
- Godot: 4.7.2 stable, official build
- Renderer: `gl_compatibility`; driver: `opengl3`; display server: `Windows`

## Limits

- These are single runs on this development machine, not acceptance thresholds or guarantees for evaluation hardware.
- The Windows graphics preference selected each adapter as confirmed by Godot's own startup output. Preference values were temporary and removed after each run.
- The process-memory counters are Godot allocator values only. Whole-process RSS/private bytes were not measured.
- The `TIME_PROCESS` monitor remains unresolved and unreliable as described above.

## Demo night 1920×1080 measurements

VERIFIED on the development laptop using the project’s Compatibility renderer. [Machine inventory](evidence/demo-night/machine.txt). The Windows per-app preference selected each adapter and was restored afterward. Raw startup lines identify the GPU. Each row links the complete 10-second idle and orbit results, including draw calls, primitives and Godot allocator memory. Whole-process memory is unavailable from these counters. VSync-on timing is display-paced. VSync-off timing measures uncapped engine intervals and does not imply the display shows each frame.

| Run | Load ms | Idle avg / p95 / max ms | Orbit avg / p95 / max ms |
|---|---:|---:|---:|
| [demo-car-amd-off](evidence/demo-night/perf-demo-car-amd-off.txt) | 3.454 | 1.13157139624349 / 1.621 / 2.662 | 1.1558650023116 / 1.638 / 3.803 |
| [demo-car-amd-on](evidence/demo-night/perf-demo-car-amd-on.txt) | 3.314 | 6.05694185342217 / 6.343 / 7.976 | 6.05993519079345 / 6.321 / 7.014 |
| [demo-car-nvidia-off](evidence/demo-night/perf-demo-car-nvidia-off.txt) | 3.634 | 1.37110680010968 / 1.68 / 6.327 | 1.351050391786 / 1.59 / 5.886 |
| [demo-car-nvidia-on](evidence/demo-night/perf-demo-car-nvidia-on.txt) | 3.302 | 6.057 / 6.276 / 10.189 | 6.05994367050275 / 6.268 / 8.848 |
| [open-car-amd-off](evidence/demo-night/perf-open-car-amd-off.txt) | 1488.798 | 1.57316860648002 / 2.251 / 4.629 | 1.62495532087734 / 2.278 / 4.102 |
| [open-car-amd-on](evidence/demo-night/perf-open-car-amd-on.txt) | 1455.387 | 6.05533595641646 / 6.339 / 7.553 | 6.06004239854633 / 6.334 / 7.194 |
| [open-car-nvidia-off](evidence/demo-night/perf-open-car-nvidia-off.txt) | 1426.837 | 1.68242042395692 / 2.158 / 18.174 | 1.67898304231028 / 2.178 / 6.322 |
| [open-car-nvidia-on](evidence/demo-night/perf-open-car-nvidia-on.txt) | 1480.039 | 6.06714008489994 / 6.276 / 30.554 | 6.05990672319806 / 6.266 / 9.354 |
| [test-assembly-amd-off](evidence/demo-night/perf-test-assembly-amd-off.txt) | 6.345 | 1.25018577322166 / 1.936 / 20.264 | 1.2185439259169 / 1.803 / 6.202 |
| [test-assembly-amd-on](evidence/demo-night/perf-test-assembly-amd-on.txt) | 5.969 | 6.0567627118644 / 6.396 / 7.262 | 5.77703290993071 / 6.443 / 19.816 |
| [test-assembly-nvidia-off](evidence/demo-night/perf-test-assembly-nvidia-off.txt) | 6.041 | 1.61467516951889 / 2.534 / 7.059 | 1.54074996148513 / 2.133 / 18.494 |
| [test-assembly-nvidia-on](evidence/demo-night/perf-test-assembly-nvidia-on.txt) | 6.302 | 6.05543220338983 / 6.282 / 6.816 | 6.07471281117182 / 6.436 / 30.718 |

VERIFIED: open-car load times in the matrix were below three seconds. A separate probe sends an Experience click as soon as the menu renders and samples the first frame after the Miata is loaded. The clock is Godot’s engine-start clock, and the probe does not measure human reaction time. [First interactive model frame](evidence/demo-night/first-interactive-frame.txt). Target hardware acceptance remains UNVERIFIED.
