
# Overnight build log

Started: 2026-12-07 (Asia/Calcutta). Permissions approved: all listed permissions. Initial verbatim brief saved to docs/overnight-brief.md before other work.

[2026-12-07 01:37:22 +05:30] Step 0 — preserve brief and establish working branch.
Changed: copied the attached brief verbatim; created append-only log and evidence folder; recorded permissions and doc-read evidence; cleared stale merge-operation metadata without changing index/worktree diffs; created branch overnight-build from main.
Commands: Copy-Item attachment to docs/overnight-brief.md; harmless PowerShell/Python/Godot/Git permission checks; git merge --quit; git switch -c overnight-build main.
Result: VERIFIED. Godot 4.7.2, Python 3.13.0a6 and PowerShell 7.7.0 ran; branch points to the same base commit as main; gh is absent. The pre-existing staged README and all unstaged changes were preserved.
Evidence: docs/evidence/permissions.txt; docs/evidence/step0-branch.txt; docs/evidence/step0-docs-read.txt.
Commit: `e208db49edd8619a4e641d7cfee1a7593e2360cb` on `overnight-build`.
[2026-12-07 01:38:11 +05:30] Step 0 commit recorded.
Changed: committed the brief preservation, permission checks, initial documentation read evidence, branch evidence, and Resume point.
Commands: git add -- STATE.md docs/overnight-brief.md docs/overnight-log.md docs/evidence; git commit --only -m "phase 0: preserve brief and establish evidence" -- <listed Step 0 paths>; git rev-parse HEAD.
Result: VERIFIED. Commit 184820f48852f592cd61ec612fe1844bf56dfcae on overnight-build; the pre-existing staged README remained staged and was not included.
Evidence: docs/evidence/permissions.txt; docs/evidence/step0-branch.txt; docs/evidence/step0-docs-read.txt.
Commit: 184820f48852f592cd61ec612fe1844bf56dfcae.
[2026-12-07 01:41:47 +05:30] Phase 0 — CI workflow inspected and local suite run.
Changed: no workflow change was needed. The existing workflow uses recursive submodule checkout, sets up Godot 4.7.2 with export templates, and calls scripts/run_tests.ps1, which runs a headless editor import before GUT and the Start scene-transition integration check.
Commands: Godot 4.7.2 console executable --help; pwsh -NoLogo -NoProfile -File .\scripts\run_tests.ps1 -Godot <discovered Godot 4.7.2 console executable>; read .github/workflows/ci.yml, scripts/run_tests.ps1, scripts/prepare_gut.ps1, .gitmodules, and git submodule status.
Result: VERIFIED locally. 32/32 GUT tests passed with 1,704 assertions; Start transition printed PASS. CI remains UNVERIFIED because gh is absent; no workflow run could be read. Branch push is pending.
Evidence: docs/evidence/phase0-start.txt; docs/evidence/phase0-godot-help.txt; docs/evidence/phase0-workflow-inspection.txt; docs/evidence/phase0-tests.txt.
Commit: `e208db49edd8619a4e641d7cfee1a7593e2360cb` on `overnight-build`.

[2026-12-07 03:19:39 +05:30] Phase 7 — release preparation evidence and version metadata completed locally.
Changed: added project version 0.1.0 to the main-menu display with a smoke test, added CHANGELOG.md, and wrote draft portable ZIP/manual export-template instructions. The export template check found no files in the Godot 4.7.2 template directory; a real Windows export attempt failed due to missing debug/release templates. Checked installer compiler commands and standard install paths; none were found.
Commands: Godot 4.7.2 `--headless --path . --export-release "Windows Desktop" build/windows/VehicleTrainingViewer.exe`; PowerShell template-root and installer-tool checks; `pwsh -NoLogo -NoProfile -File .\scripts\run_tests.ps1 -Godot <Godot 4.7.2 console executable>`; `git diff --check`.
Result: export **BLOCKED** with exit code 1 because the matching Windows templates were absent; no output executable was produced. Installer **BLOCKED** because no installer compiler was installed. GUT passed 57/57 tests with 1,808 assertions; Start transition and transform-restoration integration checks passed; full runner exit 0. Version label test passed. **VERIFIED** locally for these observations.
Evidence: docs/evidence/phase7-release-check.txt; docs/evidence/phase7-export-attempt.txt; docs/evidence/phase7-tests.txt.
Commit: `d079e148889cd4d925b08c871b3ad4d261db8aef` on `overnight-build`.

[2026-12-07 03:28:26 +05:30] Phase 8 — final local verification and traceability rebuild completed.
Changed: reran the full runner, directly audited demo-car, open-car, and test-assembly; rebuilt the requirement verification table for all 34 IDs; checked evidence paths and markdown links; added a generic/content boundary inspection record; added Git to the licence inventory as UNKNOWN; wrote the final report at the top of STATE.md.
Commands: `pwsh -NoLogo -NoProfile -File .\scripts\run_tests.ps1 -Godot <Godot 4.7.2 console executable>`; Godot 4.7.2 headless `tools/audit_package.gd` for each of the three package folders; PowerShell REQ-ID/evidence reference comparison; local Markdown-link check; `git diff --check`.
Result: VERIFIED locally. GUT 57/57 tests, 1,808 assertions; Start transition and 526 mapped transform restoration integration checks passed; runner exit 0. Each package audit result PASS and exit 0. Traceability contains 34/34 requirement rows; all cited evidence exists; documentation links resolve; diff check exit 0. CI run remains UNVERIFIED; export and installer remain BLOCKED.
Evidence: `docs/evidence/phase8-tests-and-audits.txt`; `docs/evidence/phase8-doc-review.txt`; `docs/evidence/phase8-generic-boundary-inspection.txt`.
Commit: `8c28ef6838e342602643e67a6fea8185ecce19e2` on `overnight-build`.

[2026-12-07 03:31:00 +05:30] Phase 8 review commit pushed to origin.
Command: `git push origin HEAD:refs/heads/overnight-build`.
Result: VERIFIED. Push exited 0; remote reported `6a5be75..b9924d6 HEAD -> overnight-build`. No push to main. GitHub Actions status remains UNVERIFIED because `gh` is not installed.
Evidence: `docs/evidence/phase8-push.txt`.

Correction to the Step 0 entry above: the pending commit was completed as 184820f48852f592cd61ec612fe1844bf56dfcae on overnight-build.
[2026-12-07 01:42:29 +05:30] Phase 0 evidence commit recorded.
Changed: committed local workflow inspection, confirmed Godot CLI flags, full test output, and Phase 0 Resume point.
Commands: git add -- <Phase 0 evidence>; git commit --only -m "phase 0: verify workflow and local suite" -- <Phase 0 paths>; git rev-parse HEAD.
Result: VERIFIED locally. Commit 6a5be7561995cb4c208cdfab9e379a8417aa66f4 on overnight-build. Workflow run observation remains UNVERIFIED because gh is absent.
Evidence: docs/evidence/phase0-tests.txt; docs/evidence/phase0-workflow-inspection.txt; docs/evidence/phase0-godot-help.txt.
Commit: 6a5be7561995cb4c208cdfab9e379a8417aa66f4.
[2026-12-07 01:44:11 +05:30] Phase 0 — branch pushed; CI run not observable.
Changed: pushed overnight-build to origin after Phase 0 local verification. No workflow file correction was needed because inspection confirmed the required configuration.
Command: git push origin HEAD:refs/heads/overnight-build.
Result: push exit code 0; remote created branch overnight-build. CI is UNVERIFIED because gh is not installed and the brief prohibits other network reads.
Evidence: docs/evidence/phase0-push.txt; docs/evidence/phase0-workflow-inspection.txt; docs/evidence/permissions.txt.
Commit: push includes 6a5be7561995cb4c208cdfab9e379a8417aa66f4 and 184820f48852f592cd61ec612fe1844bf56dfcae.
[2026-12-07 01:44:37 +05:30] Phase 0 push-evidence commit recorded.
Changed: committed the successful branch-push output and updated Resume point.
Commands: git add -- STATE.md docs/overnight-log.md docs/evidence/phase0-push.txt; git commit --only -m "phase 0: record branch push result" -- <listed paths>; git rev-parse HEAD.
Result: VERIFIED. Commit 776673f65779bece3d7b3ff3e1f36f9dd3b73443 on overnight-build. Remote CI remains UNVERIFIED because gh is absent.
Evidence: docs/evidence/phase0-push.txt.
Commit: 776673f65779bece3d7b3ff3e1f36f9dd3b73443.
[2026-12-07 02:03:58 +05:30] Phase 1 — uncapped OpenGL Compatibility measurements completed.
Changed: the measurement runner now starts and waits for the selected executable, disables Godot VSync and frame caps, and reports adapter, VSync mode, max FPS, memory and rendering counters. Performance documentation now records the confirmed NVIDIA and AMD OpenGL runs; REQ-014 traceability points to the measurements and remains unverified against unspecified target hardware.
Commands: Godot help confirmed --disable-vsync and --max-fps 0; the Windows per-app preference was set to GpuPreference=2; for NVIDIA and GpuPreference=1; for AMD; pwsh tools/measure_open_car_windowed.ps1; pwsh scripts/run_tests.ps1.
Result: VERIFIED. Godot startup named NVIDIA GeForce RTX 3060 Laptop GPU and AMD Radeon(TM) Graphics. Both reported VSync mode 0 and Engine max FPS 0. Frame values are in docs/performance.md. TIME_PROCESS discrepancy remains UNKNOWN and marked unreliable. Full suite: 32/32 GUT tests, 1,704 assertions, plus Start transition PASS.
Evidence: docs/evidence/phase1-settings-and-machine.txt; docs/evidence/phase1-nvidia-run.txt; docs/evidence/phase1-amd-run.txt; docs/evidence/phase1-tests.txt.
Commit: a43a79f49d04b84f58ce67f40a9c0710616447ae.
[2026-12-07 02:04:39 +05:30] Phase 1 commit recorded.
Changed: committed the uncapped OpenGL measurements for both GPUs, measurement harness flags/status output, updated performance documentation and REQ-014 traceability.
Commands: git add -- <Phase 1 paths>; git commit --only -m "phase 1: record uncapped windowed measurements" -- <Phase 1 paths>; git rev-parse HEAD.
Result: VERIFIED. Commit a022ed597082d8fe74cff6ae3b2f12a22e39e815 on overnight-build.
Evidence: docs/evidence/phase1-nvidia-run.txt; docs/evidence/phase1-amd-run.txt; docs/evidence/phase1-tests.txt; docs/evidence/phase1-settings-and-machine.txt.
Commit: a022ed597082d8fe74cff6ae3b2f12a22e39e815.
[2026-12-07 02:20:08 +05:30] Phase 2 — package auditor implemented and verified locally.
Changed: added tools/audit_package.gd and tools/package_auditor.gd with readable text and optional JSON reports; reports path completeness, duplicate IDs, missing referenced images, subtree/total triangle counts, missing approvers, and pending descriptions. Added fixture tests for complete packages, missing model mappings, unresolved data entries, duplicate IDs, missing images, missing approvers, and pending descriptions. Added CI audit steps for demo-car and open-car. Filled demo-car component mappings from the model node names; descriptions remain pending approval and approver values empty. Updated REQ-018 traceability.
Commands: Godot 4.7.2 headless editor import; Godot GUT command --headless --path . --script res://addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gexit; Godot Start transition integration script; CLI audit commands for content/demo-car and content/open-car; optional JSON audit for open-car.
Result: VERIFIED locally. GUT 39/39 passed, 1,737 assertions; Start transition PASS; both package audits PASS, exit code 0. The demo-car audit reports 344 total triangles; open-car reports 115,107 total triangles. Approver and pending-description findings are warnings, not hard failures. Workflow changes are configured but GitHub execution remains UNVERIFIED because gh is unavailable.
Evidence: docs/evidence/phase2-tests.txt; docs/evidence/phase2-demo-car-audit.txt; docs/evidence/phase2-open-car-audit.txt; docs/evidence/phase2-open-car-audit-json.txt; docs/evidence/phase2-gut-direct.txt.
Commit: a43a79f49d04b84f58ce67f40a9c0710616447ae.
[2026-12-07 02:20:58 +05:30] Phase 2 implementation commit recorded.
Changed: committed the package auditor, fixture tests, demo-car structural mapping entries, CI package-audit steps, traceability update, and raw Phase 2 evidence.
Commands: git commit --only -m "phase 2: add content package auditor" -- <Phase 2 paths>; git rev-parse HEAD.
Result: VERIFIED. Commit 2c29eb60b4b22afca9652a98816243a47b8fc0b2 on overnight-build.
Evidence: docs/evidence/phase2-tests.txt; docs/evidence/phase2-demo-car-audit.txt; docs/evidence/phase2-open-car-audit.txt.
Commit: 2c29eb60b4b22afca9652a98816243a47b8fc0b2.
[2026-12-07 02:33:40 +05:30] Phase 3 — structural explode and exterior visibility completed locally.
Changed: components schema and validator now accept optional assembly explode direction/distance; component manager derives default outward movement from assembly/model bounds, applies smooth tweening, and restores captured transforms. Added an explode slider, multi-select top-level assembly list and exterior visibility toggle. Reset all restores visibility and transforms. Updated requirements, traceability, asset specification and architecture; the test runner now includes the headless transform restore integration check.
Commands: Godot 4.7.2 headless editor import; GUT command --headless --path . --script res://addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gexit; pwsh -NoLogo -NoProfile -File .\scripts\run_tests.ps1 -Godot <Godot 4.7.2 executable>; integration scripts for Start transition and transform restoration; asset auditor CLI for demo-car and open-car; git diff --check.
Result: VERIFIED locally. GUT 46/46 passed with 1,768 assertions; full test runner exit code 0; Start transition PASS; the headless integration check restored 526 mapped transforms within 0.00001 units (maximum reported axis error 0.000000434); both package audits exited 0. No model files were changed. A physical cutaway plane/shader is not implemented; the tested internal view mechanism is exterior assembly hiding.
Evidence: docs/evidence/phase3-tests.txt; docs/evidence/phase3-runner.txt; docs/evidence/phase3-transform-restore.txt; docs/evidence/phase3-start.txt; docs/evidence/phase3-demo-car-audit.txt; docs/evidence/phase3-open-car-audit.txt.
Commit: a43a79f49d04b84f58ce67f40a9c0710616447ae.
[2026-12-07 02:35:34 +05:30] Phase 3 implementation commit recorded.
Changed: committed explode metadata validation, reversible animated transforms, exterior visibility controls, docs, tests, and evidence. The commit also includes the already-dirty viewer/package mapping and information-panel foundation required by the integrated project.
Commands: git commit --only -m "phase 3: add exploded view and exterior controls" -- <Phase 3 paths>; git rev-parse HEAD.
Result: VERIFIED. Commit 039e9ccf4d521baa7fc7d19d79348d175a87ca23 on overnight-build.
Evidence: docs/evidence/phase3-tests.txt; docs/evidence/phase3-transform-restore.txt.
Commit: 039e9ccf4d521baa7fc7d19d79348d175a87ca23.
[2026-12-07 02:47:10 +05:30] Phase 4 — package lessons and guided tour verified locally.
Changed: added lessons.schema.json and LessonValidator; optional lessons.json is now validated and loaded with the package. Added a package-derived open-car lesson sequence whose titles are only Locate: <model node name> and whose steps contain component IDs; each lesson's next link resolves. Added lesson library/player UI, step selection/navigation and component-bounds camera focus through manager signals. The existing information panel remains the data source, and pending component descriptions display the existing no-approved-data state. Updated requirements, traceability and architecture.
Commands: Python structural generation script at .godot/generate_open_car_lessons.py; Godot 4.7.2 headless editor import; GUT command --headless --path . --script res://addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gexit; pwsh -NoLogo -NoProfile -File .\scripts\run_tests.ps1 -Godot <Godot 4.7.2 executable>; Python JSON parse check.
Result: VERIFIED. Final GUT run passed 55/55 tests with 1,796 assertions; the full runner exited 0 and both lesson JSON files parsed. Attempts 1 and 2 failed before fixes: attempt 1 reported an uninferable lessons_path type and a stale queued UI label; attempt 2 rejected the JSON numeric schema version as non-integer. These were corrected and the third run passed. Lesson media paths are validated as safe relative strings but ignored by the player.
Evidence: docs/evidence/phase4-lessons-generated.txt; docs/evidence/phase4-tests-attempt1.txt; docs/evidence/phase4-tests-attempt2.txt; docs/evidence/phase4-tests-attempt3.txt; docs/evidence/phase4-tests.txt; docs/evidence/phase4-runner.txt.
Commit: a43a79f49d04b84f58ce67f40a9c0710616447ae.
[2026-12-07 02:47:55 +05:30] Phase 4 implementation commit recorded.
Changed: committed the lesson schema, validator, open-car sample lesson package data, lesson library/player UI, camera focus wiring, requirements/traceability updates, and raw test evidence including failed attempts and the passing rerun.
Commands: git commit --only -m "phase 4: add package lessons and tour player" -- <Phase 4 paths>; git rev-parse HEAD.
Result: VERIFIED. Commit 3b3fce76a70c02a6ef2d224371158ed075548218 on overnight-build.
Evidence: docs/evidence/phase4-tests.txt; docs/evidence/phase4-runner.txt.
Commit: 3b3fce76a70c02a6ef2d224371158ed075548218.
[2026-12-07 03:08:38 +05:30] Phase 5 — second swappable content package verified locally.
Changed: added 	ools/generate_test_assembly.gd, which authors three named primitive assemblies, exports model.glb with Godot's confirmed GLTFDocument API, reimports the GLB, and derives complete components/lessons data from imported node structure. Added a package.json, CC0 license text, components.json, and lessons.json under content/test-assembly. Added a package inventory test that discovers package directories and runs both the runtime ContentPackageLoader and ContentPackageAuditor; added REQ-034 and docs coverage.
Commands: Godot reflection script inspected GLTFDocument method signatures; godot --headless --path . --script res://tools/generate_test_assembly.gd; asset audit CLI for content/test-assembly; headless editor import; GUT command --headless --path . --script res://addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gexit; pwsh -NoLogo -NoProfile -File .\scripts\run_tests.ps1 -Godot <Godot 4.7.2 executable>; git diff --stat -- core viewer ui scenes.
Result: VERIFIED. Godot exported the GLB and reported 9 mapped nodes, 3 lessons, 3 assemblies, and 6 parts. The asset audit passed with zero unmapped model nodes, unresolved entries, duplicate IDs, or missing images; audit total was 12,696 triangles. The automated inventory test reports demo-car, open-car, and test-assembly all accepted by the runtime loader and auditor. GUT passed 56/56 tests with 1,807 assertions; the full runner exited 0. The application script/scene diff stat was empty; no application change was made for this package.
Evidence: docs/evidence/phase5-gltf-api.txt; docs/evidence/phase5-generation-attempt1.txt; docs/evidence/phase5-test-assembly-audit.txt; docs/evidence/phase5-tests.txt; docs/evidence/phase5-runner.txt; docs/evidence/phase5-no-app-diff.txt.
Commit: a43a79f49d04b84f58ce67f40a9c0710616447ae.
[2026-12-07 03:09:05 +05:30] Phase 5 implementation commit recorded.
Changed: committed the generated CC0 test-assembly GLB/package, generator, content inventory test, requirements/traceability/architecture updates, and raw evidence.
Commands: git commit --only -m "phase 5: add generated test package" -- <Phase 5 paths>; git rev-parse HEAD.
Result: VERIFIED. Commit 1b49f993ecb9ec143e0580c8a2e39bbe24d340d7 on overnight-build.
Evidence: docs/evidence/phase5-tests.txt; docs/evidence/phase5-no-app-diff.txt.
Commit: 1b49f993ecb9ec143e0580c8a2e39bbe24d340d7.

[2026-12-07 03:16:05 +05:30] Phase 6 — compliance and documentation completed locally.
Changed: added docs/licences.md with repository-supported dependency and asset licence evidence plus UNKNOWN labels; docs/network-audit.md with an exact static scan of 12 application scripts and one process-scoped TCP/UDP snapshot; and DRAFT user, instructor, and technical guides. Updated STATE.md.
Commands: `pwsh -NoLogo -NoProfile -File .\scripts\run_tests.ps1 -Godot <Godot 4.7.2 console executable>`; `Select-String -Path $files -Pattern $pattern -CaseSensitive:$false` against the saved runtime script inventory; Godot 4.7.2 GUI `--path C:\dev\vehicle-twin --quit-after 600` with project-scoped APPDATA/LOCALAPPDATA and `Get-NetTCPConnection`/`Get-NetUDPEndpoint` for its PID; `git diff --check`.
Result: VERIFIED locally. Static scan found no matching network tokens in application scripts. At the recorded process snapshot no TCP connections or UDP endpoints were observed; this does not establish machine-wide network inactivity. GUT passed 56/56 tests with 1,807 assertions; Start transition and 526-transform restoration integration checks passed; runner exit code 0. The exact certificate-store warning text was unavailable, so its cause and association with any request remain UNKNOWN. CI/export remain UNVERIFIED.
Evidence: docs/evidence/phase6-static-network-scan.txt; docs/evidence/phase6-runtime-script-inventory.txt; docs/evidence/phase6-runtime-network-check.txt; docs/evidence/phase6-runtime.stdout.txt; docs/evidence/phase6-runtime.stderr.txt; docs/evidence/phase6-tests.txt; docs/evidence/phase6-doc-review.txt.
Commit: a43a79f49d04b84f58ce67f40a9c0710616447ae.

[2026-12-07 11:05:09 +05:30] Review audit completed locally.
Changed: audited VERIFIED evidence citations; downgraded unsupported offline-acceptance and guide-content claims in STATE.md, retained supported traceability statuses; restored a removed isolation visibility assertion; recorded a scoped AMD 640x360 window measurement; captured test, file inventory and pending-description results.
Commands: exact commands and output are in docs/evidence/review-*.txt; GUT runner in review-tests.txt; windowed Godot harness command in review-amd-small-window.txt; git Phase 5 and branch-to-main inventory in review-git-and-content-inventory.txt.
Result: GUT 57/57, 1,809 assertions; Start and transform integration checks passed; AMD Radeon(TM) Graphics confirmed; VSync mode 0; engine max FPS 0; 640x360 sustained; idle average interval 0.656181233595799 ms, orbit 0.676445955086581 ms. One-run-per-size comparison; no push performed.
Evidence: docs/evidence/review-label-audit.txt; docs/evidence/review-test-diff.txt; docs/evidence/review-tests.txt; docs/evidence/review-amd-small-window.txt; docs/evidence/review-pending-descriptions.txt; docs/evidence/review-git-and-content-inventory.txt.
Commit: a43a79f49d04b84f58ce67f40a9c0710616447ae.


[2026-12-07 11:07:08 +05:30] Final review inventory committed.
Changed: saved the post-review full file list since main and remaining staged/untracked classification; updated STATE.md review history and resume point.
Commands: git diff --name-status main..HEAD; git status --short; git diff --check main..HEAD.
Result: inventory captured after review commit a43a79f49d04b84f58ce67f40a9c0710616447ae; no new paths were introduced by this inventory-only commit. No push performed.
Evidence: docs/evidence/review-git-and-content-inventory.txt.
Commit: a4419b2e1352709c4786eabf47b2719983c1c363.

[2026-12-07 11:52:16 +05:30] Phase 9 — engine-bay curation workflow completed and pushed.
Changed: added the name-only engine candidate report tool, blank curation CSV, guarded curation importer, source URL validation, content status banner, empty Engine Bay focus group, approved-only tree filter, About panel, tests, and traceability. No component descriptions were authored; open-car remains `demo`, all 526 descriptions are pending, and the focus group has no IDs.
Commands: `pwsh -NoLogo -NoProfile -File .\scripts\run_tests.ps1 -Godot <Godot 4.7.2 console executable>`; three `Godot --headless --path . --script res://tools/audit_package.gd -- <package>` audits; `pwsh -NoLogo -NoProfile -File .\tools\check_test_integrity.ps1 -BaseRef main`; `git push origin HEAD:refs/heads/overnight-build`.
Result: GUT 74/74, 1,884 assertions; Start and transform restoration integrations passed; all package audits PASS with exit code 0; integrity check 74 test functions / 289 assert calls vs main 25 / 95 passed; push exited 0. Main was not pushed.
Evidence: `docs/evidence/phase9-final-tests.txt`; `docs/evidence/phase9-final-package-audits.txt`; `docs/evidence/phase9-test-integrity.txt`; `docs/evidence/engine-candidate-report.txt`; `docs/evidence/phase9-curation-csv-check.txt`; `docs/evidence/phase9-push.txt`.
Commit: 41828a1ea3e7ce651c025b61ab4361873585783b.

[2026-12-07 12:27:29 +05:30] Phase 10 — curation tooling implemented and locally verified.
Changed: information panel shows selected component ID and node path with copy control; helper mode is off by default and enabled by project setting or `--curation-helper`; visible and selected mesh exports write tab-separated ID/node-name rows; export applier updates Engine Bay IDs and appends missing blank curation rows. Added requirements, traceability, usage documentation, and tests. Committed the pre-existing reproducible structure reclassifier and UID; it was run only against a temporary test-assembly copy. No descriptions were authored.
Commands: `pwsh -NoLogo -NoProfile -File .\scripts\run_tests.ps1 -Godot "C:\Users\Dhanush Kumar S\AppData\Local\Temp\vehicle-twin-godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe"`; `pwsh -NoLogo -NoProfile -File .\tools\check_test_integrity.ps1 -BaseRef main`; Godot package audits for `content/demo-car`, `content/open-car`, and `content/test-assembly`; Godot curation applier CLI on `.godot/test-data/phase10-applier`; Godot reclassifier on `.godot/test-data/reclassify-fixture`; windowed clipboard integration check; `git status`, `git diff`, and commit inspection.
Result: GUT 84/84 with 1,929 assertions; Start and transform checks passed; integrity guard passed at 84 functions / 334 assert calls versus main 25 / 95; all three package audits passed; valid applier run succeeded, unknown-ID run exited 2 without modifying either fixture file; windowed clipboard check passed. No push performed.
Evidence: `docs/evidence/phase10-tests.txt`; `docs/evidence/phase10-integrity.txt`; `docs/evidence/phase10-package-audits.txt`; `docs/evidence/phase10-applier-cli.txt`; `docs/evidence/phase10-clipboard-integration.txt`; `docs/evidence/phase10-godot-cli-help.txt`; `docs/evidence/phase10-reclassify-tool.txt`; `docs/evidence/phase10-git.txt`; `docs/evidence/phase10-workspace-review.txt`.
Commit: c35be858295d5186c54453970a71ce9b47eb2111.


[2026-12-07 13:14:40 +05:30] Phase 11 curation verification committed locally.
Changed: added the non-developer curation guide; explicitly kept the open-car CSV as a file and ignored fixture CSV imports; updated the candidate report to include node name and mesh presence; adjusted its CSV checker; updated REQ-035 and traceability; saved command/output evidence. No model or component descriptions changed.
Commands: Godot 4.7.2 headless editor import; `python tools/check_engine_curation_csv.py`; GUI launch with `-- --curation-helper`; temporary package applier/importer success and four rejection runs; `pwsh -NoLogo -NoProfile -File .\scripts\run_tests.ps1 -Godot <Godot 4.7.2 console executable>`; `pwsh -NoLogo -NoProfile -File .\tools\check_test_integrity.ps1 -BaseRef main`; `git diff --check`.
Result: GUT 84/84, 1,929 assertions; Start and transform integration checks passed; integrity guard 84 functions/334 asserts versus main 25/95 passed. Headless reimport recreated no translation resources or fixture CSV import sidecars. Candidate list: 30 rows, 15 with meshes, 9,894 total mesh triangles. **VERIFIED** — evidence files `docs/evidence/phase11-*.txt`.
Commit: 91fdcc4ec9015ff00ddc303970aaa7cec64ffbd2. Push pending; main not pushed.


[2026-12-07 13:15:30 +05:30] Phase 11 commits pushed to the feature branch.
Commands: `git push origin HEAD:refs/heads/overnight-build`; `git rev-parse HEAD`; `git rev-parse origin/overnight-build`.
Result: push exited 0; remote `overnight-build` advanced from `ad696f0` to `f0e9d6f`. `main` was not pushed. Exact output: `docs/evidence/phase11-push.txt`.
[2026-12-07 14:28:36 +05:30] Phase 12 Part A — CI export workflow inspected and artifact upload configured.
Changed: confirmed the workflow executes a real, unconditional Windows release export after tests and package audits; added an explicit PCK export and upload-artifact step for the EXE and PCK; recorded action license.
Commands: Get-Content .github/workflows/ci.yml; Get-Content export_presets.cfg; Godot 4.7.2 --help filtered for --export-release and --export-pack; Actions run list status supplied from human inspection.
Result: setup-godot@v2 requests Godot 4.7.2 and export templates (include-templates: true). Runs #1–#8 observed green by human observation. Actual build logs and downloadable artifacts were not inspected; export result remains UNVERIFIED. No workflow command is conditional or skipped.
Evidence: docs/evidence/phase12-workflow-inspection.txt; docs/evidence/phase12-actions-human-observation.txt.
Commit: e5cf512f1a557e7c5d31eead591b38b12296540b.

[2026-12-07 14:36:09 +05:30] Phase 12 Parts B–D — screenshot evidence and Unity comparison reviewed.
Changed: added a windowed 1920x1080 viewport-texture capture harness and PowerShell runner; wrote screenshot manifest, visual observations and severity-ranked defects; inspected the separate Unity project read-only and documented the comparison; updated CI traceability and State. No application defects were fixed and no Unity project content was changed.
Commands: Godot windowed capture API probe; PowerShell screenshot runner; pwsh -NoLogo -NoProfile -File .\scripts\run_tests.ps1 -Godot <Godot 4.7.2 console executable>; pwsh -NoLogo -NoProfile -File .\tools\check_test_integrity.ps1 -BaseRef main; Godot headless package audit for demo-car, open-car and test-assembly; git diff --check.
Result: 10 PNGs captured and visually inspected (1,532,388 bytes); Engine Bay screenshot skipped because its group is empty. GUT passed 84/84 tests with 1,929 assertions; Start and transform restoration passed; integrity counts 84/334 against main 25/95; all three package audits exited 0. Unity was not launched or built. Export artifact output remains UNVERIFIED. git diff --check reports one pre-existing trailing blank-line warning in docs/overnight-log.md, which was removed before final check.
Evidence: docs/evidence/phase12-capture-api-probe.txt; docs/evidence/phase12-capture-run.txt; docs/evidence/phase12-full-tests.txt; docs/evidence/phase12-integrity.txt; docs/evidence/phase12-package-audits.txt; docs/evidence/phase12-unity-inspection.txt; docs/evidence/screenshots/MANIFEST.md; docs/evidence/screenshots/OBSERVATIONS.md; docs/evidence/screenshots/DEFECTS.md.
Commit: `6796f1c` (`phase 12: capture visual and Unity evidence`), on local `overnight-build`.
Commit: `7c2f084` (`docs: record phase 12 evidence commit`), on `overnight-build`.

[2026-12-07 14:38:00 +05:30] Phase 12 commits pushed to the feature branch.
Command: `git push origin HEAD:refs/heads/overnight-build`.
Result: push exited 0; remote `overnight-build` advanced from `2439192` to `7c2f084`. `main` was not pushed. Exact output: `docs/evidence/phase12-push.txt`.
[2026-12-07 16:18:00 +05:30] Phase 13 — UI defect fixes and regression checks committed locally.
Changed: fixed About toggling and model visibility while open; component info wrapping and pending-state text; selection reveal in tree; loaded package tree status; lesson panel title/layout; exploded bounds and reset framing; structural hide labels; selection highlight. Added windowed real-input reproduction/capture tooling and layout/control regression coverage. Commit `4fcb1c1cb205eae52a29ca1b199ca999c67e65ea`.
Commands: `pwsh -NoLogo -NoProfile -File .\scripts\run_tests.ps1 -Godot "C:\Users\Dhanush Kumar S\AppData\Local\Temp\vehicle-twin-godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe"`; `pwsh -NoLogo -NoProfile -File .\tools\check_test_integrity.ps1 -BaseRef main`.
Result: GUT 90/90 tests, 2,086 assertions; Start scene transition and exact transform-restoration integrations passed. Integrity guard passed at 90 test functions / 372 assert calls vs main 25 / 95. **VERIFIED** — `docs/evidence/phase13-full-tests.txt`, `docs/evidence/phase13-integrity.txt`.
Evidence: before-fix real-input runs `docs/evidence/phase13-repro-before-1920.txt`, `phase13-repro-before-1366.txt`; after-fix runs `docs/evidence/phase13-ui-1920-final4.txt`, `phase13-ui-1366-final2.txt`; code/test commit only. Screenshot metadata/review docs and PNG evidence are prepared for the next commit. No push yet.
[2026-12-07 16:20:00 +05:30] Phase 13 — visual evidence review committed locally.
Changed: recorded the before/after review, screenshot manifest and observations; added 20 inspected PNGs for 1920x1080 and 1366x768 plus the pre-fix baseline captures; updated traceability and STATE.md. Screenshot PNG total is 3,309,296 bytes. **VERIFIED** — screenshot files and `docs/evidence/screenshots/MANIFEST.md`.
Commands: capture commands and raw windowed UI event output are in the screenshot manifest and `docs/evidence/phase13-ui-1920-final4.txt`, `phase13-ui-1366-final2.txt`; full suite and guard outputs are in `docs/evidence/phase13-full-tests.txt` and `phase13-integrity.txt`.
Result: 20 after-fix PNGs were inspected (10 each resolution); Engine Bay screenshot skipped because focus group IDs are empty. Fixed items and unresolved hide-semantics/still-image limits are recorded in `DEFECTS.md`. Commit `3dff3fb` (`phase 13: record visual defect verification`). Push pending; main not pushed.
[2026-12-07 16:22:00 +05:30] Phase 13 — branch push completed.
Command: `git push origin HEAD:refs/heads/overnight-build`; verified with `git rev-parse HEAD` and `git ls-remote origin refs/heads/overnight-build`.
Result: push exited 0; remote feature branch advanced from `ec3a2e7` to `fd06c5b`; local and remote tips matched at `fd06c5b7b40ed3cb5c0d6d992d0f070fde981cfe`. Main was not pushed. **VERIFIED** — `docs/evidence/phase13-push.txt`.
[2026-12-07 16:25:00 +05:30] Phase 13 — final branch synchronization verified.
Commands: `git push origin HEAD:refs/heads/overnight-build`; `git rev-parse HEAD`; `git ls-remote origin refs/heads/overnight-build`.
Result: the push of commit `fd06c5b` exited 0 and advanced the branch to `63a2500`; local and remote hashes matched at `63a25002d8b1be9708687ea1721704714cfa4b8b`. Exact output was observed in the final task command. `main` was not pushed.
[2026-12-07 16:27:00 +05:30] Phase 13 — documented remaining cosmetic attribution issue.
Changed: added raw Markdown markers in the visible attribution as an open cosmetic item, supported by About screenshots at both resolutions. No app code changed.
Commit: the defect-list update is included in the Phase 13 documentation commits. Push pending.

[2026-12-07 17:02:35 +05:30] Phase 14 — export filtering and generated-file tooling committed.
Changed: Windows preset excludes docs, tests, tools, addons, vendor dependencies, scripts, incoming assets and build output; added scoped PNG sidecar/import-cache cleanup tool and external-package loader verification script. Commit `f51ef216eba11490beaed184d5b69d6e184e4fca` on `overnight-build`.
Commands: Godot `--headless --path . --export-pack "Windows Desktop" build/windows/VehicleTrainingViewer.pck`; Godot headless editor import after running `python tools/clean_generated_assets.py`; `git check-ignore -v` for a real docs PNG sidecar and `.godot/imported` cache file; Godot `--script res://tools/verify_external_package.gd -- <package path>`.
Result: PCK export exited 0, size 21,599,972 bytes, 74 listed resources and zero docs/tests/tools/addons/vendor/scripts/incoming paths; 11 duplicate UID warnings named the local `build/windows/open-car` package copy. Deleting 60 PNG sidecars and 234 cache files then importing regenerated 60 sidecars and 224 cache files, exit 0. External package loader check passed. **VERIFIED** — `docs/evidence/phase14-export-final.txt`, `phase14-reimport.txt`, `phase14-generated-ignore.txt`, `phase14-external-package.txt`.

[2026-12-07 17:02:35 +05:30] Phase 14 — local verification completed; final documentation and branch push pending.
Changed: corrected hide control wording without changing handlers; updated the label assertion, guide, traceability row, screenshot manifest/observations/defects, and inspected hide-state PNGs at both resolutions. Added export audit and current evidence records.
Commands: `& <Godot 4.7.2 console> --path . --script res://tools/reproduce_ui_defects.gd -- 1920x1080 <screenshot folder>`; same command with `1366x768`; `pwsh -NoLogo -NoProfile -File .\scripts\run_tests.ps1 -Godot <Godot 4.7.2 console>`; `pwsh -NoLogo -NoProfile -File .\tools\check_test_integrity.ps1 -BaseRef main`; `& <Godot console> --headless --path . --export-release "Windows Desktop" build/windows/VehicleTrainingViewer.exe`.
Result: Both real-input screenshot runs exited 0 with `UI_FAIL_COUNT=0`; GUT 90/90, 2,086 assertions, Start and transform restoration checks passed; integrity 90 test functions / 372 assertions vs main 25 / 95. Windows release export exited 1 due missing 4.7.2 debug/release templates. No local EXE was produced. **VERIFIED / BLOCKED** — `docs/evidence/phase14-hide-label-1920.txt`, `phase14-hide-label-1366.txt`, `phase14-full-tests.txt`, `phase14-integrity.txt`, `phase14-windows-export-final.txt`.

[2026-12-07 17:06:53 +05:30] Phase 14 — hide-control label and regression evidence committed.
Changed: renamed the visible checkbox text to `Hide selected assemblies` without changing its handler behavior; updated the matching unit assertion, curation guide, REQ-016 traceability, screenshot observations, manifest and defect list. Recorded passing test and integrity output. Commit `00126b55716b307fad6908bfd1a01806c2feb2f5` on `overnight-build`.
Command: `git show --format=fuller --stat --no-renames 00126b55716b307fad6908bfd1a01806c2feb2f5`; recorded in `docs/evidence/phase14-commit-inspection.txt`.
Result: committed. The staged `README.md` was not included.

[2026-12-07 17:15:12 +05:30] Phase 14 — generated package PNG sidecars ignored and cleanup scope expanded.
Changed: replaced path-specific PNG import sidecar ignore rules with `*.png.import`; cleanup tool now removes regenerated PNG sidecars under both `docs/` and `content/` plus `.godot/imported` cache files. Commit `297ccce3349998d403ac54eafdd3025dbeae46ed` on `overnight-build`.
Commands: `git commit --only -m "phase 14: ignore and clean package PNG sidecars" -- .gitignore tools/clean_generated_assets.py`; `git rev-parse HEAD`.
Result: verified 70 sidecars removed and regenerated (60 docs, 10 content/open-car), 246 imported-cache files regenerated; headless import exited 0. Rebuilt PCK exited 0 at 16,690,740 bytes; one duplicate UID warning for the local open-car verification copy; no paths from excluded categories. GUT 90/90 and integrity 90/372 vs main 25/95 passed afterward. **VERIFIED** — `docs/evidence/phase14-reimport-all-assets.txt`, `phase14-export-final.txt`, `phase14-full-tests.txt`, `phase14-integrity.txt`.

[2026-12-07 17:16:51 +05:30] Phase 14 — final export evidence and local verification refreshed.
Changed: wrote the package/export audit, saved final filtered PCK output, recorded package and omitted-resource sizes, ignore proof, external-package load, and both local Windows export attempt outputs. No feature behavior changed in this step.
Commands and raw output: `docs/evidence/phase14-export-final.txt`, `phase14-export-content-sizes.txt`, `phase14-generated-ignore.txt`, `phase14-external-package.txt`, `phase14-windows-export-final.txt`, `phase14-full-tests.txt`, `phase14-integrity.txt`.
Result: final filtered PCK export exit 0, 16,690,740 bytes, 74 stored resources, zero stored paths in excluded categories, one duplicate-UID warning from the adjacent verification copy. External package loader check passed. Windows release export exit 1 because both 4.7.2 Windows templates are absent; no EXE exists. GUT 90/90, 2,086 assertions, Start and transform-restore checks passed; guard 90/372 against main 25/95. Export audit docs/evidence commit pending. **VERIFIED / BLOCKED**.

[2026-12-07 17:19:36 +05:30] Phase 14 — output comparison and CI observability recorded.
Changed: added evidence comparing the first filtered PCK and the final PCK, plus a local check for CI-status tooling/PR identity.
Commands: PowerShell comparison of `Storing File: res://` paths in `phase14-export-filter-test.txt` and `phase14-export-final.txt`; `Get-Command gh -ErrorAction SilentlyContinue`; `rg -n "PR #|pull request|pull_request|/pull/" docs STATE.md`.
Result: both PCK logs list 74 identical resource paths while their PCK byte sizes differ (21,599,988 vs 16,690,740); cause is UNKNOWN. `gh` is not installed; the connected diagnostics tool requires a PR number, and no PR number was found in local project records. CI status cannot be read from the available context. **VERIFIED / UNKNOWN** — `docs/evidence/phase14-export-compare.txt`, `docs/evidence/phase14-ci-observability.txt`.

[2026-12-07 17:23:50 +05:30] Phase 14 — export audit/evidence commit pushed to the feature branch.
Command: `git push origin HEAD:refs/heads/overnight-build`.
Result: exit 0; remote advanced `f49264e..623a02f`, `HEAD -> overnight-build`. `main` was not pushed. Exact raw output: `docs/evidence/phase14-push.txt`. CI status was not read: `gh` is absent and the connected PR diagnostics tool requires a PR number, which was not available from local records. **VERIFIED / UNOBSERVABLE** — `docs/evidence/phase14-push.txt`, `phase14-ci-observability.txt`.

[2026-12-07 17:25:39 +05:30] Phase 14 — push-record commit prepared for branch synchronization.
Changed: recorded the successful push of `623a02f` in State and the overnight log; added commit inspection output for that record commit. Commit `b3056fa7d421994b6e921ecfb7349e840b5c98e0` is on `overnight-build`.
Command: `git show --format=fuller --stat --no-renames b3056fa7d421994b6e921ecfb7349e840b5c98e0`; raw output is in `docs/evidence/phase14-commit-inspection.txt`.
Result: local push-record commit verified. Branch push for this record commit remains pending.

[2026-12-07 17:27:34 +05:30] Phase 14 — final local branch synchronization verified.
Command: `git push origin HEAD:refs/heads/overnight-build`.
Result: exit 0; remote advanced `623a02f..b819f08`, `HEAD -> overnight-build`. No main push. Raw output: `docs/evidence/phase14-final-push.txt`. The subsequent State/log record commit is being synchronized separately; GitHub CI status remains unobservable without a PR number for the available diagnostics connector.

[2026-12-07 18:17:00 +05:30] Phase 15 — PCK investigation, external package cleanup, and Windows smoke-test pipeline prepared.
Changed: retained PCK cause as UNKNOWN (same 74 resource paths and identical checked export settings, but the earlier binary/per-resource sizes are unavailable; one older log differs from export evidence by 16 bytes); moved only the generated `build/windows/open-car` verification copy to `C:\dev\twin-runtime-test\open-car`; added verification-only `--smoke-test <absolute-package-folder>` startup handling and parser tests; changed CI to stage EXE/PCK/all content packages, try an exported-EXE headless smoke test, ZIP the portable folder, print ZIP/folder sizes, and upload it; added REQ-045 and traceability.
Commands: `& <Godot 4.7.2> --help`; `& <Godot 4.7.2> --headless --path . -- --smoke-test C:\dev\vehicle-twin\content\open-car`; corresponding missing-folder and missing-argument cases; `& <Godot 4.7.2> --headless --script res://tools/verify_external_package.gd -- C:\dev\twin-runtime-test\open-car`; `& <Godot 4.7.2> --headless --editor --path . --quit`; `pwsh -NoLogo -NoProfile -File .\scripts\run_tests.ps1 -Godot <Godot 4.7.2>`; `pwsh -NoLogo -NoProfile -File .\tools\check_test_integrity.ps1 -BaseRef main`; PCK settings compare and evidence inventory commands.
Result: local smoke load passed (package `1990 Mazda Miata NA`, 526 component records, 115107 triangles, exit 0); invalid folder exit 1; missing argument exit 2. External package loader exited 0. Fresh headless editor scan exited 0 with zero duplicate-UID warnings. GUT 94/94 tests, 2096 assertions; Start transition and 526 transform-restoration integration checks passed. Integrity 94 test functions / 382 assert calls vs main 25 / 95 passed. Local Windows export remains unavailable because templates are absent; exported EXE, CI smoke result, portable ZIP and its size are UNVERIFIED. `README.md` remains staged and untouched. **VERIFIED locally / UNVERIFIED / UNKNOWN**.
Evidence: `docs/pck-size-investigation.md`; `docs/windows-smoke-test.md`; `docs/evidence/phase15-pck-settings.txt`, `phase15-external-package.txt`, `phase15-headless-import.txt`, `phase15-godot-argument-help.txt`, `phase15-smoke-test-local.txt`, `phase15-full-tests.txt`, `phase15-integrity.txt`, `phase15-untracked-evidence-audit.txt`. Commit hash pending.
[2026-12-07 18:20:00 +05:30] Phase 15 implementation and evidence committed locally.
Commit: `68cb7fb8d0b0c8a7e61548c7b2347ca70208b135` (`phase 15: add Windows smoke verification pipeline`) on `overnight-build`. The commit includes smoke argument handling/tests, docs/traceability, CI portable release packaging and smoke attempt, local evidence, and the two prior screenshots referenced by committed screenshot docs. Staged `README.md` was excluded. Push pending.
[2026-12-07 18:21:00 +05:30] Phase 15 — feature branch push completed.
Command: `git push origin HEAD:refs/heads/overnight-build`.
Result: exit 0; remote advanced `f6f5fe3..330eae2`, `HEAD -> overnight-build`. No push to `main`. Exact output: `docs/evidence/phase15-push.txt`. The workflow run and artifact remain unobserved; `gh` is unavailable. **VERIFIED push / UNVERIFIED CI**.
[2026-12-07 18:22:00 +05:30] Phase 15 — push-record commit synchronized.
Command: `git push origin HEAD:refs/heads/overnight-build`; remote-tip confirmation: `git ls-remote origin refs/heads/overnight-build`.
Result: push exited 0; remote advanced `330eae2..8c05f55`, and local/remote feature tips matched at `8c05f555fcbe21829bc2b0d49d0dd0dbc7f76b1d`. Output appended to `docs/evidence/phase15-push.txt`. No push to `main`. CI status is unobservable because `gh` is absent and other network reads are restricted. **VERIFIED push / UNVERIFIED CI**.

[2026-12-07] Phase 16 — cb08cf4 pushed to overnight-build. Run #20 evidence: handover-run.txt and handover-failure.txt. Corrected Windows console selection and created the export directory. Push output: 8f1c745..cb08cf4 HEAD -> overnight-build. Retry #21.

[2026-12-07] Phase 16 — a897cca pushed after run #21 showed SMOKE_TEST_PASS after the shell exit check. Run #22 and draft PR #1 passed. Downloaded and smoked the artifact locally: exit 0. Evidence: handover-retry-failure.txt, handover-green.txt, handover-artifact.txt, handover-pr.txt. Local tests and integrity passed. Unity folder absent, local OpenXR docs unavailable in checked paths, and Higgsfield key absent. Windowed reference probe and all 16 reference captures succeeded. Evidence: handover-environment.txt and handover-render.txt.

[2026-12-07] Phase 17 — preserved the opening prototype on tutorial-flow in a72bb8c. Commands and workspace output: docs/evidence/tutorial-git-inventory.txt.

[2026-12-07] Phase 17 — d236067 added tutorial narration metadata and CSV import. Python fixture tests passed. Evidence: docs/evidence/tutorial-importer-tests.txt. Windowed input, movie and local suite evidence: tutorial-capture.txt, tutorial-movie.txt, tutorial-full-tests.txt and tutorial-integrity.txt.

[2026-12-07] Phase 17 — 5d82d13 pushed to tutorial-flow. Command: git push origin HEAD:refs/heads/tutorial-flow. Result: new remote branch. Draft PR #2 targets overnight-build. Check command and output: docs/evidence/tutorial-pr-checks.txt.

[2026-12-08] Phase 18 — 6b5945e added course CSV validation and SRT formatting. Full runner and integrity guard passed. Raw commands and outputs: docs/evidence/video-course-tests.txt and video-course-integrity.txt. Godot movie writer recorded S9 with the same model and the fallback caption. Evidence: docs/evidence/video-course-recording.txt. No generation submitted.
