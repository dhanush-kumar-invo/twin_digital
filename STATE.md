# Project state

## Final report — 2026-12-07

The project is **not finished for customer deployment**. Work is on branch `overnight-build`; `main` was not pushed. Phase 8 commit `b9924d637efdd5f6f3a8e0c95643e945e4a1b9f1` was pushed to `origin/overnight-build` (push exited 0); raw output is `docs/evidence/phase8-push.txt`.

### Completed and VERIFIED locally

- Phase 8 suite: GUT 57/57 tests passed with 1,808 assertions; Start transition and transform-restoration checks passed; all three package audits exited 0. **VERIFIED** — `docs/evidence/phase8-tests-and-audits.txt`.
- Package completeness/auditor, generic viewer, component controls, lessons, and swappable package flows are covered by tests. **VERIFIED** — rows in `docs/traceability.md` and phase evidence.
- App version `0.1.0` is visible and test-covered. **VERIFIED** — `docs/evidence/phase7-tests.txt`.

### Done but UNVERIFIED

- CI workflow is configured for recursive submodule checkout, Godot 4.7.2, headless import through the test runner, tests, package audit, and Windows export. A GitHub Actions run/result was not observable because `gh` is not installed. **UNVERIFIED** — `docs/evidence/phase0-workflow-inspection.txt`, `docs/evidence/permissions.txt`.
- Development-machine performance was measured on NVIDIA and AMD adapters, but target evaluation hardware and thresholds are undefined. `TIME_PROCESS` remains unreliable with unresolved cause. **UNVERIFIED / UNKNOWN** — `docs/performance.md`.
- Static network scan and one process snapshot are bounded evidence, not an offline acceptance demonstration. **UNVERIFIED** — `docs/network-audit.md`.
- User, instructor and technical guides are drafts. D3 deployment documentation acceptance remains partial; an administrator guide is absent. **UNVERIFIED** — the three `docs/*-guide.md` files.
- PDS wording comes from the supplied text; its provenance as the original PDF page is unconfirmed. **UNVERIFIED** — `context.md`, `docs/requirements.md`.

### BLOCKED

- Windows export: Godot reported `No export template found at the expected path` for `windows_debug_x86_64.exe` and `windows_release_x86_64.exe`; export exited 1 and produced no executable. **BLOCKED** — `docs/evidence/phase7-export-attempt.txt`.
- Installer: no Inno Setup, NSIS, WiX, or Advanced Installer compiler was found. Portable ZIP instructions are draft only. **BLOCKED** — `docs/evidence/phase7-release-check.txt`, `docs/portable-release.md`.

### UNKNOWN

- Cause of the Godot certificate-store warning and whether it accompanied any request; original warning text was not retained.
- Cause of the `Performance.TIME_PROCESS` discrepancy.
- Demo-car creator/source; rights chain of open-car embedded images/materials; and independent licence confirmation for Git, Python/PowerShell, and CI actions. See `docs/licences.md`.
- Customer T-90 model structure, accuracy, completeness, and approved component text until supplied and reviewed.

### Human actions still required

1. Supply authorized T-90 assets and source data; approve component names, descriptions, and mappings.
2. Confirm unresolved content and dependency licences for distribution.
3. Install matching Godot 4.7.2 export templates, export a Windows build, and test offline installation on a clean machine.
4. Review the pushed branch's GitHub Actions run and logs; no green CI result is claimed here.
5. Launch the application and manually exercise the viewer on target hardware; approve performance limits.
6. Confirm the supplied PDS text against its original PDF page.

### Commit history

- Phase 0: `184820f48852f592cd61ec612fe1844bf56dfcae`, `6a5be7561995cb4c208cdfab9e379a8417aa66f4`, `776673f65779bece3d7b3ff3e1f36f9dd3b73443`
- Phase 1: `a022ed597082d8fe74cff6ae3b2f12a22e39e815`
- Phase 2: `2c29eb60b4b22afca9652a98816243a47b8fc0b2`, `c17b13f6f7405bfce2f2df4dc474423fb8fa4df7`
- Phase 3: `039e9ccf4d521baa7fc7d19d79348d175a87ca23`, `60b0b64cd499f73205e1eb00973012ec8cad33ee`
- Phase 4: `3b3fce76a70c02a6ef2d224371158ed075548218`, `a518ff2d1c8c69d6215d4e9ac640843ddbf6c2ae`
- Phase 5: `1b49f993ecb9ec143e0580c8a2e39bbe24d340d7`, `02acf90c3d53c8f8e7f9b2d627ae7bd13797b8fb`
- Phase 6: `e208db49edd8619a4e641d7cfee1a7593e2360cb`, `bc5e8ea76e27b7600376c8a5a2bad11332f3f95d`
- Phase 7: `d079e148889cd4d925b08c871b3ad4d261db8aef`, `579421cb3ba5273311298f4d46a5fb2ed37ed91a`
- Phase 8: `8c28ef6838e342602643e67a6fea8185ecce19e2`.

## Resume point

- Current phase: Phase 8 (Final review), local tests/audits and traceability rebuild complete; final branch push pending. **VERIFIED locally** — `docs/evidence/phase8-tests-and-audits.txt`, `docs/evidence/phase8-doc-review.txt`. Commit `8c28ef6838e342602643e67a6fea8185ecce19e2`.
- Last completed step: all 34 requirement IDs appear in traceability; GUT passed 57/57 with 1,808 assertions; Start and transform restoration checks passed; audits for demo-car, open-car, and test-assembly exited 0. **VERIFIED** — Phase 8 evidence.
- Next step: none. The reviewed branch was pushed; GitHub Actions run status remains unobserved. **VERIFIED push** — `docs/evidence/phase8-push.txt`; CI **UNVERIFIED**.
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
