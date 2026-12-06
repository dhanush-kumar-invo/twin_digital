# Project state

## Resume point

- Current phase: Phase 1 (Honest performance), not started. **UNVERIFIED**.
- Last completed step: Phase 0 inspected the CI workflow and ran the local suite: 32/32 GUT tests passed with 1,704 assertions, followed by a passing Start transition check. The branch push succeeded. **VERIFIED** — see `docs/evidence/phase0-workflow-inspection.txt`, `docs/evidence/phase0-tests.txt`, and `docs/evidence/phase0-push.txt`; commits `6a5be7561995cb4c208cdfab9e379a8417aa66f4` and `184820f48852f592cd61ec612fe1844bf56dfcae`.
- Next step: disable vsync/frame caps for the measurement harness and run the project's OpenGL Compatibility renderer on both GPUs, capturing the adapter identity from Godot. **UNVERIFIED**.
- Open blockers: `gh` is not installed. **BLOCKED** — the CI run triggered by the branch push cannot be read with available local tooling; report it as unverified.

Updated: 2026-12-07

## Current baseline

- Godot 4.7.2 project for an offline generic vehicle viewer with swappable local packages.
- `content/demo-car` is the display-only demo package; `content/open-car` contains the Miata GLB, attribution, and model-derived component mappings.
- Package loading, structural component classification, a data-driven information panel, a damped camera controller, component tree, manager-mediated selection and visibility, and assembly isolation are present. `content/open-car` currently classifies as 10 assemblies, 249 parts, and 267 helpers. The latest local GUT suite reports 32/32 tests passing with 1,704 assertions, followed by a passing Start scene-transition check. CI has not been run.
- `docs/requirements.md` remains marked Draft because the PDS wording source has not been confirmed as the original PDF.

## Current work

Component `kind` validation from node structure, single-child meshless wrapper collapse in the component tree, the components.json-driven information panel, measurement tooling, tests, and traceability are implemented. No exploded view, lessons, or video features are in scope.

`docs/performance.md` records headless load measurements for both packages, a strictly windowed `gl_compatibility` baseline, and a windowed open-car run explicitly forced onto `AMD Radeon(TM) Graphics` with Godot 4.7.2 `--rendering-method forward_plus --gpu-index 1` (Vulkan). The AMD run captured 10 seconds idle and 10 seconds scripted orbit, callback frame intervals, draw calls, primitives, adapter identity, and Godot static-memory counters. Godot did not expose whole-process RSS/private bytes through the captured monitors; those were not measured separately. The `Performance.TIME_PROCESS` averages exceed the callback interval averages; the cause could not be determined, so those monitor figures are documented as unreliable. A Windows per-application Power saving preference was tried with the OpenGL executable but selected the NVIDIA GPU; that temporary preference was removed. No optimization was performed.

## Verification note

Inspecting or editing the GitHub Actions workflow does not establish that CI has executed. Report CI status as unrun unless a workflow result is directly available.

The workflow checks out submodules recursively. Its test script performs `godot --headless --editor --path <project> --quit` before launching GUT, so local GLB imports (including embedded textures) are generated before test execution. The workflow itself has not been run in this task.
