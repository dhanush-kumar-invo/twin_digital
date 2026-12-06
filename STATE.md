# Project state

## Resume point

- Current phase: Phase 6 (Compliance and documentation), complete locally. **VERIFIED** — `docs/evidence/phase6-static-network-scan.txt`, `docs/evidence/phase6-runtime-network-check.txt`, and `docs/evidence/phase6-tests.txt`. Commit `e208db49edd8619a4e641d7cfee1a7593e2360cb`.
- Last completed step: wrote the dependency/content licence inventory, bounded static and runtime network audit, and DRAFT user, instructor, and technical guides. Static scan found no network-related tokens in the inventoried application scripts; one runtime process snapshot found no TCP/UDP endpoint. GUT passed 56/56 tests with 1,807 assertions; Start transition and transform restoration checks passed; full runner exit 0. **VERIFIED** — evidence paths above.
- Next step: Phase 7 release preparation — check installed export templates and attempt Windows export; inspect installed installer tooling, then record portable-release instructions if none is available. **UNVERIFIED**.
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

## Current work

- The windowed measurement tool disables VSync and frame caps, records renderer/adapter identity, and captures 10 seconds idle plus 10 seconds scripted orbit. **VERIFIED** — `docs/evidence/phase1-nvidia-run.txt` and `docs/evidence/phase1-amd-run.txt`.
- `docs/performance.md` records the NVIDIA and AMD OpenGL Compatibility results and machine details. **VERIFIED** — raw outputs in `docs/evidence/phase1-nvidia-run.txt`, `docs/evidence/phase1-amd-run.txt`, and `docs/evidence/phase1-settings-and-machine.txt`.
- Godot did not capture whole-process RSS/private bytes; only Godot allocator counters are recorded. **VERIFIED** — measurement JSON in both Phase 1 output files.
- The `TIME_PROCESS` monitor exceeds callback interval averages, and its cause could not be determined. The figure is marked **UNKNOWN** and unreliable in `docs/performance.md`.

## Verification note

- The workflow checks out submodules recursively, configures Godot 4.7.2, and runs a headless editor import before GUT. **VERIFIED by inspection** — `docs/evidence/phase0-workflow-inspection.txt`.
- The local test runner completed successfully. **VERIFIED** — `docs/evidence/phase1-tests.txt`.
- GitHub Actions execution after pushing `overnight-build` is **UNVERIFIED** because `gh` is absent and no run log was accessible using the approved tools; see `docs/evidence/phase0-push.txt` and `docs/evidence/permissions.txt`.
