# Project state

## Demo Readiness Scorecard

**PARTIAL:** The civilian viewer rehearsal and Windows release are verified. Semantic assembly labels and approved maintenance instruction remain outstanding.

| Moment | Readiness | Evidence and boundary |
|---|---|---|
| Orbit and zoom | READY — VERIFIED | Rehearsal input moved the camera and zoomed. |
| Select from the tree | READY — VERIFIED | Tree click selected and highlighted a component. |
| Select from the model | READY — VERIFIED | Viewport click selected a textured model mesh and synced the tree. |
| Hide selected assemblies | PARTIAL | Structural hide passed. Interior or exterior meaning remains unapproved. |
| Isolate and restore | READY — VERIFIED | Both actions passed through viewer buttons. |
| Explode and reset | READY — VERIFIED | Bounds fit at the tested midpoint and Reset all cleared the explode state. |
| Lesson library and guided step | PARTIAL | Sample guidance renders and highlights. Approved oil-change text and mapped parts are missing. |
| Load second package | READY — VERIFIED | F10 and picker worked locally; exported EXE accepted a separate folder added after export. |
| About and credits | READY — VERIFIED | Miata attribution visible without raw Markdown markers. |
| Return to start | READY — VERIFIED | F6 returned to the menu at both resolutions. |

[Input runs and reviewed stills](docs/evidence/demo-night/OBSERVATIONS.md) · [Export and swap](docs/evidence/demo-night/task-5-artifact.txt) · [Exported GUI](docs/evidence/demo-night/task-5-gui.txt)


## Resume point

- VR spike: VERIFIED locally, 112/112 GUT tests and 2,227 assertions, two integration scripts, windowed desktop fallback, and headless open-car scene load. See docs/evidence/vr-spike-tests.txt, vr-spike-fallback.txt, vr-spike-scene.txt and vr-spike-integrity.txt. BLOCKED here on an active PC OpenXR runtime. Quest Link session, tracking, stereo, trigger bindings, panel readability and comfort are UNVERIFIED. Use docs/vr-test-script.md for the headset check.

- Demo review: VERIFIED locally, 107/107 GUT tests, 2,213 assertions and both integration scripts. The integrity guard recorded 107 tests and 402 assertion call sites. The stage probe measured 4,611.508 ms to the first rendered model frame. See docs/evidence/demo-night/review-tests.txt, review-integrity.txt and review-startup.txt. Course scope and recording validation remain open.

- Demo night Task 8: VERIFIED suite, integrity, three package audits and requirement coverage. PARTIAL overall; approved maintenance content and semantic labels remain outstanding. Final push VERIFIED at e4e0dfe; draft PR #4 and run #28 passed. See docs/evidence/demo-night/task-8-push.txt and final-ci.txt. Resume with the human content handoff. Evidence: docs/evidence/demo-night/.


- Phase 18 is on video-tool. Four existing generated clips counted, no new jobs submitted. Cost UNKNOWN. S9 sample recorded with the original loaded Miata. Course CSV is empty. S4b and S5–S8 BLOCKED pending approved course content and node mappings. Evidence: docs/evidence/video-course-inventory.txt, video-course-nodes.txt, video-course-recording.txt and video-course-tests.txt.

- Phase 17 is on tutorial-flow. VERIFIED: local Tutorial entry and same-model handover at both capture sizes, local OGV recording and decoded sample frames, 94 passing GUT tests and passing integrity guard. See docs/tutorial-verification.md and its raw evidence. UNVERIFIED: released tutorial playback. BLOCKED: oil-change content pending author choice and approved script; Higgsfield key absent. Draft PR targets overnight-build.

- Current phase: Phase 16 on overnight-build. CI run #22 passed at a897cca. Downloaded ZIP 88,724,692 bytes, EXE 109,513,728 bytes, PCK 21,603,600 bytes. Exported EXE accepted --headless and loaded adjacent open-car with exit 0. VERIFIED — docs/evidence/handover-green.txt and handover-artifact.txt.
- Last completed step: compared the two PCK records, moved the generated verification copy to `C:\dev\twin-runtime-test\open-car`, added application smoke-test argument handling and unit coverage, and updated CI to assemble/smoke/package the portable Windows artifact. Preset settings match the earlier recorded preset; both export logs list the same 74 paths. PCK size cause is **UNKNOWN**. External package load passed and a fresh import scan reported zero duplicate-UID warnings. **VERIFIED locally** — `docs/pck-size-investigation.md`; `docs/evidence/phase15-pck-settings.txt`, `phase15-external-package.txt`, `phase15-headless-import.txt`.
- Latest local suite: GUT 94/94 tests, 2,096 assertions; Start transition and 526 transform restoration checks passed. Integrity guard: 94 test functions / 382 assertion calls versus main 25 / 95. **VERIFIED** — `docs/evidence/phase15-full-tests.txt`, `phase15-integrity.txt`.
- Smoke mode: local source-project run on open-car printed the package name, 526 components and 115,107 triangles, exit 0; invalid package exit 1; missing argument exit 2. Godot help confirms `--headless` and `--` user-argument handling. **VERIFIED locally; exported EXE UNVERIFIED** — `docs/windows-smoke-test.md`; `docs/evidence/phase15-smoke-test-local.txt`, `phase15-godot-argument-help.txt`.
- Workspace audit: two previously untracked after-fix screenshots were referenced by committed screenshot documents and will be included. Older untracked evidence without a committed-document reference remains untouched; see `docs/evidence/phase15-untracked-evidence-audit.txt`. Staged `README.md` is left unchanged and contains only `# twin_digital`.
- Next step: GUI rendering of the downloaded artifact remains UNVERIFIED. Video generation tooling is BLOCKED because HIGGSFIELD_API_KEY is absent. Unity audit skipped because its requested directory does not exist. Local Godot 4.7 OpenXR documentation UNKNOWN — docs/evidence/handover-environment.txt.
- Open blockers: offline installer and clean-machine installation remain outstanding. PCK size gap remains UNKNOWN. GitHub CLI is available by absolute path. Draft PR #1 passed verification at a897cca — docs/evidence/handover-pr.txt.

- Previous phase: Phase 14 export hygiene and hide-control wording is complete on `overnight-build`. Phase commits `f51ef216`, `00126b5`, `297ccce`, `623a02f`, `b3056fa`, and `b819f08` are local; commit `b819f08` was pushed to `origin/overnight-build`. **VERIFIED** — `docs/evidence/phase14-final-push.txt`; no push to `main` occurred.
- Last completed step: filtered PCK export, generated PNG sidecar/cache delete-and-reimport check, external-folder package-loader check, and real-input screenshot runs at 1920x1080 and 1366x768. `Hide selected assemblies` is visible in both inspected hide-state screenshots and its behavior is unchanged. **VERIFIED** — `docs/evidence/phase14-export-final.txt`, `phase14-reimport-all-assets.txt`, `phase14-generated-ignore.txt`, `phase14-external-package.txt`, `phase14-hide-label-1920.txt`, `phase14-hide-label-1366.txt`.
- Last local verification: GUT 90/90, 2,086 assertions; Start transition and exact transform restoration integrations passed; integrity guard 90 test functions / 372 assert calls vs main 25 / 95. **VERIFIED** — `docs/evidence/phase14-full-tests.txt`, `docs/evidence/phase14-integrity.txt`.
- Next step: no repository work remains in this scope. CI status is unobservable without a PR number for the available diagnostics tool; report that limit with the completed push result.
- Open blockers: local Windows export templates are absent, so no EXE could be produced; the exported executable itself was not run. The external package was loaded through the project loader from beside the intended EXE location, not from an exported application. GitHub CLI is unavailable and the diagnostics connector requires a PR number; post-push CI status may not be observable. Hide behavior remains structural and does not semantically identify interior/exterior. **BLOCKED / UNVERIFIED / PARTIAL** — see Phase 14 and screenshot evidence below.

## Phase 14 export hygiene and hide label

- The Windows preset now excludes `docs/*,tests/*,tools/*,addons/*,vendor/*,scripts/*,incoming/*,build/*`. The final local pack export succeeded with exit 0 and produced a 16,690,740-byte PCK. Its log lists 74 stored resources and zero paths under excluded categories; package metadata/imported resources are present, but the pack log has no raw `model.glb` entries. Full package loading was checked from the adjacent external folder. One duplicate-UID warning identifies the `build/windows/open-car` verification copy of `content/open-car/model.glb`. An earlier trial was 21,599,988 bytes with the same resource paths; cause is **UNKNOWN**. **VERIFIED** — `docs/evidence/phase14-export-final.txt`, `phase14-export-compare.txt`, `phase14-external-package.txt`.
- A package copy next to the intended EXE location loaded through `ContentPackageLoader` and `tools/verify_external_package.gd`. This is a loader test from the source-project process, not an exported-EXE test. **VERIFIED (limited scope)** — `docs/evidence/phase14-external-package.txt`.
- Deleting 70 PNG import sidecars (60 in docs, 10 in content/open-car) and 246 `.godot/imported` cache files, then importing headless, regenerated all 70 sidecars and 246 cache files; generated paths are ignored by Git. **VERIFIED** — `docs/evidence/phase14-reimport-all-assets.txt`, `phase14-generated-ignore.txt`.
- The same Windows release command as CI exited 1 because Godot 4.7.2 Windows debug/release templates were not installed. No EXE size exists. **BLOCKED** — `docs/evidence/phase14-windows-export-final.txt`.
- The hide-control text is now “Hide selected assemblies”; the handler behavior was not changed. UI captures passed with `UI_FAIL_COUNT=0` at both resolutions, and the hide-state PNGs were visually inspected. **VERIFIED** — `docs/evidence/phase14-full-tests.txt`, `phase14-hide-label-1920.txt`, `phase14-hide-label-1366.txt`, and `docs/evidence/screenshots/MANIFEST.md`.
- Test integrity passed: 90 test functions / 372 assert calls against main's 25 / 95. **VERIFIED** — `docs/evidence/phase14-integrity.txt`.

## Phase 12 CI observation

- GitHub Actions runs #1 `b252236` (main), #2 `6a5be75`, #3 `b9924d6`, #4 `b26e360`, #5 `41828a1`, #6 `ad696f0`, #7 `f0e9d6f`, and #8 `2439192` (runs #2–#8 on `overnight-build`) were reported green from the Actions page screenshot. **VERIFIED by human observation**, not by a command. Evidence note: `docs/evidence/phase12-actions-human-observation.txt`.
- The workflow's Windows release command is real and has no `if` condition. Godot 4.7.2 and export templates are provisioned by `chickensoft-games/setup-godot@v2` with `include-templates: true`. The export command/configuration is **VERIFIED by inspection**; actual executable/PCK output and downloadable artifacts remain **UNVERIFIED** until a run log/artifact is reviewed. Evidence: `docs/evidence/phase12-workflow-inspection.txt`.

## Final report — 2026-12-07

The project is **not finished for customer deployment**. Work is on branch `overnight-build`; `main` was not pushed. Phase 8 commit `b9924d637efdd5f6f3a8e0c95643e945e4a1b9f1` was pushed to `origin/overnight-build` (push exited 0); raw output is `docs/evidence/phase8-push.txt`.

### Completed and VERIFIED locally

- Phase 9 engine candidate/case-insensitive name search and blank curation CSV: 30 candidates/rows, only component ID and node name populated; open-car descriptions remain pending (526/526); Engine Bay focus group remains empty. **VERIFIED** — `docs/evidence/engine-candidate-report.txt`, `docs/evidence/phase9-curation-csv-check.txt`.
- Curation importer validation and approved-entry overwrite guard passed fixture tests; CLI imported one temporary fixture row and preserved an unlisted pending entry. **VERIFIED** — `docs/evidence/phase9-final-tests.txt`, `docs/evidence/phase9-importer-cli.txt`.
- Content-status validation/banner, focus-group framing/isolation/restore, approved display-name/filter, and About panel passed tests. All three package manifests identify their packages as demos; open-car reports `demo`. **VERIFIED** — `docs/evidence/phase9-final-tests.txt`, `docs/evidence/phase9-final-package-audits.txt`, `docs/evidence/phase9-curation-csv-check.txt`.
- Test-integrity check compared 25 test functions/95 assert calls on `main` with 74/289 in the worktree and passed. Git history shows commit `039e9ccf4d521baa7fc7d19d79348d175a87ca23` removed the isolated-panel assertion while restructuring the fixture to add a wrapper and second mesh; its commit message records no explicit reason. Review commit `a43a79f49d04b84f58ce67f40a9c0710616447ae` restored the panel assertion. **VERIFIED** — `docs/evidence/phase9-test-integrity.txt`, `docs/evidence/phase9-assertion-history.txt`.
- Latest full suite: GUT 74/74 tests, 1,884 assertions; Start and transform-restoration checks passed; demo-car, open-car, and test-assembly audits passed. **VERIFIED** — `docs/evidence/phase9-final-tests.txt`, `docs/evidence/phase9-final-package-audits.txt`.
- The first Phase 9 suite attempt failed on an importer type-inference parse error and a focus-group validation path not reached by direct component validation. Both were corrected; the failed output is retained. **VERIFIED history** — `docs/evidence/phase9-tests-attempt1.txt`; corrected run — `docs/evidence/phase9-final-tests.txt`.

- Final review suite: GUT 57/57 tests passed with 1,809 assertions; Start transition and transform-restoration checks passed; all three package audits exited 0. **VERIFIED** — `docs/evidence/review-tests.txt`.
- Package completeness/auditor, generic viewer, component controls, lessons, and swappable package flows are covered by tests. **VERIFIED** — rows in `docs/traceability.md` and phase evidence.
- App version `0.1.0` is visible and test-covered. **VERIFIED** — `docs/evidence/phase7-tests.txt`.

### Done but UNVERIFIED

- CI workflow is configured for recursive submodule checkout, Godot 4.7.2, tests, package audits, Windows release export, PCK export, and artifact upload. Runs #1–#8 were observed green on the Actions page. **VERIFIED by human observation** for run status; export output/artifact availability remains **UNVERIFIED**. `gh` is not installed. **VERIFIED / UNVERIFIED** — `docs/evidence/phase12-actions-human-observation.txt`, `docs/evidence/phase12-workflow-inspection.txt`.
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
4. Review a post-change Actions run and download its Windows export artifacts; runs #1–#8 were green by human observation, but the newly added artifact upload has not yet been observed.
5. Launch the application and manually exercise the viewer on target hardware; approve performance limits.
6. Confirm the supplied PDS text against its original PDF page.

### Phase 9 delivery

- Implementation commit `41828a1ea3e7ce651c025b61ab4361873585783b` was pushed to `origin/overnight-build`; push exited 0. **VERIFIED** — `docs/evidence/phase9-push.txt`.

### Phase 10 local result

- Phase 10 commit `c35be858295d5186c54453970a71ce9b47eb2111` is on local branch `overnight-build`; it has not been pushed. **VERIFIED** — `docs/evidence/phase10-git.txt`.
- Component ID and node path display; copy-ID button; opt-in curation mode; visible/selected TSV export; and Engine Bay export applier are implemented and tested. **VERIFIED** — `docs/evidence/phase10-tests.txt`, `docs/evidence/phase10-clipboard-integration.txt`, `docs/evidence/phase10-applier-cli.txt`.
- Curation helper is disabled by default; the project setting and `--curation-helper` user argument enable it. Godot help confirms `--` forwards user arguments to `OS.get_cmdline_user_args()`. **VERIFIED** — `docs/evidence/phase10-tests.txt`, `docs/evidence/phase10-godot-cli-help.txt`.
- No component descriptions were written. The export applier was run only against a temporary package under `.godot/test-data`; open-car package files and model were not changed. **VERIFIED** — `docs/evidence/phase10-applier-cli.txt`; package audits in `docs/evidence/phase10-package-audits.txt`.
- Current integrity counts are 84 test functions / 334 assert calls versus main at 25 / 95; all three package audits passed. **VERIFIED** — `docs/evidence/phase10-integrity.txt`, `docs/evidence/phase10-package-audits.txt`.
- The previously untracked structure reclassifier was run against a temporary copy of `content/test-assembly`; it reclassified 9 entries and exited 0. It was not run on a shipped package. **VERIFIED** — `docs/evidence/phase10-reclassify-tool.txt`.
- Workspace review retained the staged README, historical evidence files, measurement-tool UID, and Godot-generated CSV import sidecars; no files were deleted. The reclassifier source and UID were committed as reproducible tooling. **VERIFIED** — `docs/evidence/phase10-workspace-review.txt`, `docs/evidence/phase10-git.txt`.
- The initial headless clipboard assertion failed because the headless display server returned an empty clipboard value; the test now checks the button's ID handoff, and a windowed check passed against the actual system clipboard API. **VERIFIED history** — `docs/evidence/phase10-tests-attempt1.txt`; corrected tests and integration — `docs/evidence/phase10-tests.txt`, `docs/evidence/phase10-clipboard-integration.txt`.

## Commit history

- Phase 0: `184820f48852f592cd61ec612fe1844bf56dfcae`, `6a5be7561995cb4c208cdfab9e379a8417aa66f4`, `776673f65779bece3d7b3ff3e1f36f9dd3b73443`
- Phase 1: `a022ed597082d8fe74cff6ae3b2f12a22e39e815`
- Phase 2: `2c29eb60b4b22afca9652a98816243a47b8fc0b2`, `c17b13f6f7405bfce2f2df4dc474423fb8fa4df7`
- Phase 3: `039e9ccf4d521baa7fc7d19d79348d175a87ca23`, `60b0b64cd499f73205e1eb00973012ec8cad33ee`
- Phase 4: `3b3fce76a70c02a6ef2d224371158ed075548218`, `a518ff2d1c8c69d6215d4e9ac640843ddbf6c2ae`
- Phase 5: `1b49f993ecb9ec143e0580c8a2e39bbe24d340d7`, `02acf90c3d53c8f8e7f9b2d627ae7bd13797b8fb`
- Phase 6: `e208db49edd8619a4e641d7cfee1a7593e2360cb`, `bc5e8ea76e27b7600376c8a5a2bad11332f3f95d`
- Phase 7: `d079e148889cd4d925b08c871b3ad4d261db8aef`, `579421cb3ba5273311298f4d46a5fb2ed37ed91a`
- Phase 8: `8c28ef6838e342602643e67a6fea8185ecce19e2`; review `a43a79f49d04b84f58ce67f40a9c0710616447ae`, inventory `a4419b2e1352709c4786eabf47b2719983c1c363`.


Updated: 2026-12-07

## Current baseline

- The Godot executable reported version 4.7.2. **VERIFIED** — `docs/evidence/phase0-godot-help.txt`.
- Offline operation is a project constraint; no network-disabled workflow acceptance test was run. **UNVERIFIED** — bounded checks are in `docs/network-audit.md`.
- `content/demo-car`, `content/open-car`, and `content/test-assembly` are present and were accepted by the runtime loader and package auditor. **VERIFIED** — `docs/evidence/review-tests.txt`.
- Package validation, loading, information panel, camera, component tree, selection, visibility, isolation, explosion, exterior hiding, lessons, and inventory passed the latest local GUT suite. **VERIFIED** — `docs/evidence/review-tests.txt`.
- The requirements document is marked Draft because `context.md` labels the supplied PDS source as a secondary summary rather than a confirmed original PDF page. **VERIFIED** — `docs/evidence/review-guide-and-pds-labels.txt`.

## Phase 6 findings

- `docs/licences.md` records local licence evidence and explicitly marks independently unconfirmed entries **UNKNOWN**. **VERIFIED** — exact file read and captured local license records in `docs/evidence/review-license-records.txt`.
- `docs/network-audit.md` records a static scan of the application-script inventory and a single local process endpoint snapshot. It does not claim machine-wide absence of network activity. **VERIFIED** — corresponding `docs/evidence/phase6-*.txt` files.
- The saved evidence/log search found no certificate-store warning text; the warning's cause and whether a request accompanied it remain **UNKNOWN**. **VERIFIED search result** — `docs/evidence/review-certificate-search.txt`.
- The three guides carry DRAFT headings. **VERIFIED** — exact headings in `docs/evidence/review-guide-and-pds-labels.txt`.
- The claim that every guide statement was cross-checked against a verified feature was not established by the earlier file-existence/draft-heading check. **UNVERIFIED**.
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

## Review status

- Evidence audit: opened each evidence file cited by a VERIFIED row in `docs/traceability.md` and each substantive VERIFIED claim in this file. The cited test, audit, measurement, transform, workflow, and push artifacts include their command and captured output. The negative generic-boundary and certificate searches record their search command and no-match output. **VERIFIED** — `docs/evidence/review-label-audit.txt` and the source evidence linked per row.
- Downgraded claims: the earlier combined baseline claim that the project was an offline generic viewer was split; Godot 4.7.2 remains **VERIFIED**, while offline acceptance remains **UNVERIFIED** because no network-disabled workflow test was run. The claim that all guide contents had been cross-checked against verified features was changed from **VERIFIED** to **UNVERIFIED**; only their DRAFT headings are verified.
- Test review: `main` has 25 unit test functions and the current tree has 57. No test function is missing and no test-skip/ignore directive was found. A committed diff had dropped the assertion that the isolated panel stayed visible; that assertion was restored, and the complete suite passed 57/57 with 1,809 assertions. **VERIFIED** — `docs/evidence/review-test-diff.txt`, `docs/evidence/review-tests.txt`.
- Phase 5 commit `1b49f993ecb9ec143e0580c8a2e39bbe24d340d7`: 21 files changed, 842 insertions, 6 deletions. The changed-file list for commits since `main` is saved in `docs/evidence/review-git-and-content-inventory.txt`; the review commit adds its documented evidence/tools and this review record.
- Pending descriptions: demo-car 7/7, open-car 526/526, test-assembly 9/9. **VERIFIED** — exact Python command and raw output in `docs/evidence/review-pending-descriptions.txt`.
- AMD window-size comparison: the corrected run forced a 640 × 360 client area for the entire sampling period on AMD Radeon(TM) Graphics, with VSync off and no frame cap. Idle average interval changed from 1.15113489871087 ms in the earlier AMD run to 0.656181233595799 ms; orbit average changed from 1.24694089775561 ms to 0.676445955086581 ms. **VERIFIED observation; single-run comparison only** — `docs/evidence/review-amd-small-window.txt`; the first failed sizing attempt is separately retained as `docs/evidence/review-amd-small-window-attempt1.txt`.
- Evidence-dependent files committed by this review: `tools/measure_packages.ps1` (referenced by the saved Phase 0 performance record) and `tools/measure_small_window_review.ps1` (the exact runner used for the successful 640 × 360 measurement). README and unrelated generated/reclassification files have no dependent evidence and remain untouched.
- No feature was added and no push was made during this review.

## Phase 11 status — 2026-12-07

- Godot's previous `csv_translation` processing was inspected. `content/open-car/curation.csv.import` now selects `keep`; fixture CSVs are protected by `tests/fixtures/curation/.gdignore`. Deleted generated translation outputs did not reappear after a successful headless editor import, and the open-car CSV checker read all 30 candidate rows. **VERIFIED** — `docs/evidence/phase11-csv-import-inspection.txt`, `docs/evidence/phase11-keep-import-probe.txt`, `docs/evidence/phase11-csv-reimport.txt`, `docs/evidence/phase11-csv-reader-check.txt`.
- The candidate search report lists 30 node-name matches. Fifteen have meshes; their total is 9,894 triangles. No semantic identification was applied. **VERIFIED** — `docs/evidence/phase11-engine-candidate-report.txt`.
- `docs/curation-guide.md` records the tested helper launch, visibility export workflow, export applier command, CSV import command, and exact validation messages. Commands were exercised on temporary fixtures; the guide does not authorize or add any component descriptions. **VERIFIED** — `docs/evidence/phase11-gui-launch.txt`, `docs/evidence/phase11-user-args.txt`, `docs/evidence/phase11-guide-commands.txt`, `docs/evidence/phase11-csv-rejection-messages.txt`.
- Full GUT suite: 84/84 passing, 1,929 assertions; Start and transform-restoration integration checks passed. Integrity guard: current 84 test functions and 334 assert calls, versus main 25/95; passed. **VERIFIED** — `docs/evidence/phase11-full-tests.txt`, `docs/evidence/phase11-integrity.txt`.

## Phase 13 push

- UI defect repair and visual evidence commits were pushed to `origin/overnight-build`; the remote tip matched local commit `63a25002d8b1be9708687ea1721704714cfa4b8b` at the final verification. `main` was not pushed. **VERIFIED** — final `git push`, `git rev-parse HEAD`, and `git ls-remote` output was observed in the task run; `docs/evidence/phase13-push.txt` records the preceding successful push.


## Phase 15 push result

- Commit `330eae2e51b72096f86616be98960cd94891441b` was pushed successfully to `origin/overnight-build`; raw command output is `docs/evidence/phase15-push.txt`. No push to `main` occurred. **VERIFIED**.
- The updated workflow has not been inspected in a GitHub run. Exported EXE execution and portable artifact size/content remain **UNVERIFIED**. `gh` is unavailable locally.
- Follow-up state/log record commit `8c05f555fcbe21829bc2b0d49d0dd0dbc7f76b1d` is also confirmed at the remote `overnight-build` tip. Exact push and `ls-remote` output is appended in `docs/evidence/phase15-push.txt`. **VERIFIED**.
