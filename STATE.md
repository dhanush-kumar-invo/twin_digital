# Project state

## Resume point

- Current phase: Phase 2 (Asset checker CLI), not started. **UNVERIFIED**.
- Last completed step: Phase 1 measured open-car with Godot 4.7.2 `gl_compatibility` on NVIDIA and AMD, with Godot VSync disabled and `max_fps=0`; Godot startup output confirmed both adapters. The full test script passed 32/32 GUT tests with 1,704 assertions and the Start transition check. **VERIFIED** — see `docs/evidence/phase1-nvidia-run.txt`, `docs/evidence/phase1-amd-run.txt`, and `docs/evidence/phase1-tests.txt`.
- Next step: implement the package audit CLI, add fixture tests for each requested check, and include both content packages in CI. **UNVERIFIED**.
- Open blockers: the CI workflow run from the branch push is **UNVERIFIED** because `gh` is not installed. `Performance.TIME_PROCESS` remains **UNKNOWN** and unreliable; see `docs/performance.md`.

Updated: 2026-12-07

## Current baseline

- Godot 4.7.2 project for an offline generic vehicle viewer with swappable local packages. **VERIFIED** — `docs/evidence/phase0-godot-help.txt` and `docs/evidence/phase0-tests.txt`.
- `content/demo-car` and `content/open-car` are present; open-car mappings and local loading are exercised by the test suite. **VERIFIED** — `docs/evidence/phase1-tests.txt`.
- Package validation, structural component classification, package loading, information panel, camera, component tree, selection, visibility, and assembly isolation tests passed in the latest full local suite. **VERIFIED** — `docs/evidence/phase1-tests.txt`.
- The requirements document remains marked Draft because the PDS wording source is not confirmed as the original PDF page. **VERIFIED** — `docs/evidence/step0-docs-read.txt`.

## Current work

- The windowed measurement tool disables VSync and frame caps, records renderer/adapter identity, and captures 10 seconds idle plus 10 seconds scripted orbit. **VERIFIED** — `docs/evidence/phase1-nvidia-run.txt` and `docs/evidence/phase1-amd-run.txt`.
- `docs/performance.md` records the NVIDIA and AMD OpenGL Compatibility results and machine details. **VERIFIED** — raw outputs in `docs/evidence/phase1-nvidia-run.txt`, `docs/evidence/phase1-amd-run.txt`, and `docs/evidence/phase1-settings-and-machine.txt`.
- Godot did not capture whole-process RSS/private bytes; only Godot allocator counters are recorded. **VERIFIED** — measurement JSON in both Phase 1 output files.
- The `TIME_PROCESS` monitor exceeds callback interval averages, and its cause could not be determined. The figure is marked **UNKNOWN** and unreliable in `docs/performance.md`.

## Verification note

- The workflow checks out submodules recursively, configures Godot 4.7.2, and runs a headless editor import before GUT. **VERIFIED by inspection** — `docs/evidence/phase0-workflow-inspection.txt`.
- The local test runner completed successfully. **VERIFIED** — `docs/evidence/phase1-tests.txt`.
- GitHub Actions execution after pushing `overnight-build` is **UNVERIFIED** because `gh` is absent and no run log was accessible using the approved tools; see `docs/evidence/phase0-push.txt` and `docs/evidence/permissions.txt`.
