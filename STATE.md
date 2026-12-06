# Project state

## Resume point

- Current phase: Phase 7 (Release preparation), complete locally with export and installer **BLOCKED**. **VERIFIED** — `docs/evidence/phase7-release-check.txt`, `docs/evidence/phase7-export-attempt.txt`, and `docs/evidence/phase7-tests.txt`. Commit `d079e148889cd4d925b08c871b3ad4d261db8aef`.
- Last completed step: added the in-app version label (`0.1.0`) and `CHANGELOG.md`. The Windows export was attempted and failed because both matching 4.7.2 Windows templates are absent; no installer compiler was found. Wrote manual template installation and portable ZIP steps to `docs/portable-release.md`. GUT passed 57/57 tests with 1,808 assertions; Start transition and transform restoration checks passed; full runner exit 0. **VERIFIED** — evidence paths above.
- Next step: Phase 8 final review — run full suite and package audits, rebuild traceability with statuses/evidence, write final summary at top of STATE.md, then push `overnight-build` only. **UNVERIFIED**.
- Open blockers: the branch CI run remains **UNVERIFIED** because `gh` is not installed. `Performance.TIME_PROCESS` remains **UNKNOWN** and unreliable; see `docs/performance.md`. A direct GUT run reported a temporary output path under the Windows user AppData directory; whether it wrote persistent data there is **UNKNOWN** (see `docs/evidence/phase2-gut-direct.txt`). Future test runs must use the project-scoped APPDATA setup in `scripts/run_tests.ps1`.

Updated: 2026-12-07

## Current baseline

- Godot 4.7.2 project for an offline generic vehicle viewer with swappable local packages. **VERIFIED** — `docs/evidence/phase0-godot-help.txt` and `docs/evidence/phase0-tests.txt`.
- `content/demo-car`, `content/open-car`, and `content/test-assembly` are present; all are exercised through the runtime loader and package auditor. **VERIFIED** — `docs/evidence/phase5-tests.txt` and `docs/evidence/phase5-test-assembly-audit.txt`.
- Package validation, package loading, information panel, camera, component tree, selection, visibility, isolation, assembly explosion, exterior hiding, lesson validation/navigation/focus, and package inventory passed the latest GUT suite. **VERIFIED** — `docs/evidence/phase5-tests.txt`.
- The requirements document remains marked Draft because the PDS wording source is not confirmed as the original PDF page. **VERIFIED** — `docs/evidence/step0-docs-read.txt`.

## Phase 6 findings

- `docs/licences.md` records local licence evidence and explicitly marks independently unconfirmed entries **UNKNOWN**. **VERIFIED by repository inspection** — package licence files, GUT licence file, local Godot MIT banner, and `docs/dependencies.md`.
- `docs/network-audit.md` records a static scan of the application-script inventory and a single local process endpoint snapshot. It does not claim machine-wide absence of network activity. **VERIFIED** — corresponding `docs/evidence/phase6-*.txt` files.
- The original certificate-store warning text was not found in retained evidence; its cause and whether a request accompanied it remain **UNKNOWN**. **VERIFIED as an evidence search result** — `docs/network-audit.md`; prior retained-log searches are summarized in the phase log.
- The three guides are marked DRAFT and only describe features exercised by local tests/evidence. **VERIFIED by document review** — `docs/user-guide.md`, `docs/instructor-guide.md`, `docs/technical-guide.md`.
- CI execution and Windows export remain **UNVERIFIED**; no GitHub CLI is installed. Clean-machine installation remains **NOT STARTED**.

## Phase 7 findings

- Godot 4.7.2 Windows export templates are not installed: the checked template root contains no files, and the export failed because `windows_debug_x86_64.exe` and `windows_release_x86_64.exe` are absent. **BLOCKED** — `docs/evidence/phase7-release-check.txt`, `docs/evidence/phase7-export-attempt.txt`.
- No Inno Setup, NSIS, WiX, or Advanced Installer command/compiler was found in PATH or checked standard locations. Installer is **BLOCKED**; portable ZIP steps are documented but **UNVERIFIED** — `docs/evidence/phase7-release-check.txt`, `docs/portable-release.md`.
- In-app version `0.1.0` is visible on the main menu and covered by a passing smoke test. **VERIFIED** — `tests/unit/test_project_smoke.gd`, `docs/evidence/phase7-tests.txt`.
- A Windows binary, installer, portable ZIP, and clean-machine installation have not been produced or checked. **NOT STARTED**.

## Current work

- The windowed measurement tool disables VSync and frame caps, records renderer/adapter identity, and captures 10 seconds idle plus 10 seconds scripted orbit. **VERIFIED** — `docs/evidence/phase1-nvidia-run.txt` and `docs/evidence/phase1-amd-run.txt`.
- `docs/performance.md` records the NVIDIA and AMD OpenGL Compatibility results and machine details. **VERIFIED** — raw outputs in `docs/evidence/phase1-nvidia-run.txt`, `docs/evidence/phase1-amd-run.txt`, and `docs/evidence/phase1-settings-and-machine.txt`.
- Godot did not capture whole-process RSS/private bytes; only Godot allocator counters are recorded. **VERIFIED** — measurement JSON in both Phase 1 output files.
- The `TIME_PROCESS` monitor exceeds callback interval averages, and its cause could not be determined. The figure is marked **UNKNOWN** and unreliable in `docs/performance.md`.

## Verification note

- The workflow checks out submodules recursively, configures Godot 4.7.2, and runs a headless editor import before GUT. **VERIFIED by inspection** — `docs/evidence/phase0-workflow-inspection.txt`.
- The local test runner completed successfully. **VERIFIED** — `docs/evidence/phase1-tests.txt`.
- GitHub Actions execution after pushing `overnight-build` is **UNVERIFIED** because `gh` is absent and no run log was accessible using the approved tools; see `docs/evidence/phase0-push.txt` and `docs/evidence/permissions.txt`.
