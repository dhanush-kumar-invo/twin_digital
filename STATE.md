# Project state

## Resume point

- Current phase: Phase 3 (Exploded view and cutaway), complete locally. **VERIFIED** — `docs/evidence/phase3-tests.txt`, `docs/evidence/phase3-transform-restore.txt`, `docs/evidence/phase3-start.txt`, `docs/evidence/phase3-demo-car-audit.txt`, and `docs/evidence/phase3-open-car-audit.txt`.
- Last completed step: Phase 3 added validated optional assembly explode vectors/distances, an animated explode slider, top-level exterior assembly selection/toggle, and Reset all restoration. GUT passed 46/46 tests with 1,768 assertions; the Start transition and headless transform integration check passed. The integration check restored all 526 mapped transforms within 0.00001 units. Phase 3 commit: `039e9ccf4d521baa7fc7d19d79348d175a87ca23`. **VERIFIED** — evidence files above.
- Next step: begin Phase 4 (Lessons) after rereading the phase instructions, Resume point, and log tail. **UNVERIFIED**.
- Open blockers: the branch CI run remains **UNVERIFIED** because `gh` is not installed. `Performance.TIME_PROCESS` remains **UNKNOWN** and unreliable; see `docs/performance.md`. A direct GUT run reported a temporary output path under the Windows user AppData directory; whether it wrote persistent data there is **UNKNOWN** (see `docs/evidence/phase2-gut-direct.txt`). Future test runs must use the project-scoped APPDATA setup in `scripts/run_tests.ps1`.

Updated: 2026-12-07

## Current baseline

- Godot 4.7.2 project for an offline generic vehicle viewer with swappable local packages. **VERIFIED** — `docs/evidence/phase0-godot-help.txt` and `docs/evidence/phase0-tests.txt`.
- `content/demo-car` and `content/open-car` are present; open-car mappings and local loading are exercised by the test suite and package auditor. **VERIFIED** — `docs/evidence/phase3-tests.txt`, `docs/evidence/phase3-demo-car-audit.txt`, and `docs/evidence/phase3-open-car-audit.txt`.
- Package validation, package loading, information panel, camera, component tree, selection, visibility, isolation, assembly explosion and exterior hiding passed the latest GUT suite. **VERIFIED** — `docs/evidence/phase3-tests.txt`.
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
