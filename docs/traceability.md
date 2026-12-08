# Test traceability

**PDS 36 mapping status:** Draft. Requirement mappings use the supplied wording in `context.md`; the source is not confirmed as the original PDF page. A requirement can be VERIFIED locally while customer T-90 content or release acceptance remains outstanding.

## Deliverable coverage matrix

| PDS deliverable | Requirements covering it | Coverage status |
|---|---|---|
| D1 — “Interactive 3D system depicting all internal components of the T-90 tank.” | REQ-003, REQ-004, REQ-005, REQ-006, REQ-008, REQ-009, REQ-013, REQ-014, REQ-016, REQ-017, REQ-018, REQ-031, REQ-035, REQ-036, REQ-038, REQ-043, REQ-044 | Covered by requirements. |
| D2 — “User friendly software module allowing trainees to interact with internal parts.” | REQ-001, REQ-002, REQ-003, REQ-008, REQ-009, REQ-010, REQ-013, REQ-014, REQ-015, REQ-017, REQ-025, REQ-026, REQ-027, REQ-028, REQ-029, REQ-030, REQ-032, REQ-033, REQ-034, REQ-037, REQ-038, REQ-039, REQ-042, REQ-043 | Covered by requirements. |
| D3 — “Technical documentation and software installers for deployment across training institutes.” | REQ-019, REQ-020, REQ-021, REQ-022, REQ-023, REQ-024, REQ-040, REQ-045 | Requirements assigned; implementation and verification status appears below. |

No D1–D3 deliverable currently lacks an assigned requirement. “Covered by requirements” indicates trace links exist; it does not mean implementation or acceptance is complete. REQ-007, REQ-011, and REQ-012 are derived constraints, not PDS deliverables.

## Requirement verification status

Statuses reflect observed evidence, not assumed acceptance. `VERIFIED` means the stated condition was exercised by the cited test/inspection. `PARTIAL`, `UNVERIFIED`, `BLOCKED`, and `NOT STARTED` retain their stated limits.

| Requirement | PDS 36 reference / derived constraint | Test or inspection | Status | Evidence |
|---|---|---|---|---|
| REQ-001 | D2 — “User friendly software module allowing trainees to interact with internal parts.” | `tests/integration/start_button_transition.gd` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-002 | D2 | `test_viewer_has_a_folder_picker_for_runtime_packages` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-003 | D1; D2 | `test_valid_components_and_manifest_are_accepted`; `test_unknown_component_kind_is_rejected`; `test_component_kinds_follow_mesh_descendants_and_child_count`; `test_open_car_package_loads_with_complete_component_mapping` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-004 | D1 | `test_missing_required_fields_fail_with_field_names` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-005 | D1 | `test_duplicate_component_ids_fail_with_both_locations` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-006 | D1 | `test_bad_json_field_types_fail_clearly` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-007 | Derived constraint — customer T-90 content arrives later; an authorized sample package supports development. | `test_demo_package_loads_from_its_folder` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-008 | D1; D2 | Runtime UI swaps the Miata and test assembly in the same viewer. | VERIFIED | [task-3-1920x1080.txt](evidence/demo-night/task-3-1920x1080.txt) |
| REQ-009 | D1; D2 | Auditor fixtures cover mapping mismatch, but no test verifies both missing-file and unresolved-node-path messages in the application flow. | NOT STARTED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-010 | D2 | `test_failed_package_load_keeps_previously_loaded_model` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-011 | Derived constraint — defence deployment may use disconnected systems; privacy rules prohibit telemetry. | Static/runtime observations exist, but no offline-disabled-network workflow test was run. | UNVERIFIED | `docs/evidence/phase6-static-network-scan.txt`; `docs/evidence/phase6-runtime-network-check.txt` |
| REQ-012 | Derived constraint — institute deployment requires authorized assets and recorded rights. | `docs/licences.md`; evidence contains unresolved provenance and licence items. | PARTIAL | `docs/licences.md`; `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-013 | D1; D2 | Source inspection plus package-derived content tests; no vehicle-specific fact tokens found in generic runtime scripts. | VERIFIED by inspection/test | `docs/evidence/phase8-generic-boundary-inspection.txt`; `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-014 | D1; D2 | Development laptop matrix completed; customer hardware and acceptance limits remain unknown. | UNVERIFIED for target acceptance | [performance.md](performance.md) |
| REQ-015 | D2 | `test_malformed_package_shows_local_error` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-016 | D1 | Real input exercised a chosen assembly. Semantic interior coverage remains unverified. | VERIFIED for structural hide and restore | [task-3-1366x768.txt](evidence/demo-night/task-3-1366x768.txt) |
| REQ-017 | D1; D2 | `test_isolation_and_restore_preserve_visibility` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-018 | D1 | Final audit found no unresolved model-node or component mappings for the Miata demo. Customer content remains pending. | VERIFIED for demo mapping | [task-8-audit-open-car.txt](evidence/demo-night/task-8-audit-open-car.txt) |
| REQ-019 | D3 — “Technical documentation and software installers for deployment across training institutes.” | DRAFT user guide inspection; deployment release acceptance remains open. | PARTIAL | `docs/user-guide.md`; `docs/evidence/phase6-doc-review.txt` |
| REQ-020 | D3 | DRAFT instructor guide exists; no administrator guide is present. | PARTIAL | `docs/instructor-guide.md`; `docs/evidence/phase6-doc-review.txt` |
| REQ-021 | D3 | DRAFT technical guide inspection; release review remains open. | PARTIAL | `docs/technical-guide.md`; `docs/evidence/phase6-doc-review.txt` |
| REQ-022 | D3 | CI produced a working portable EXE. Installer and clean-machine acceptance remain outstanding. | BLOCKED for installer; portable EXE VERIFIED | [task-5-artifact.txt](evidence/demo-night/task-5-artifact.txt) |
| REQ-023 | D3 | Version display test passes, but no versioned installer release exists. | NOT STARTED | `docs/evidence/phase7-tests.txt`; `CHANGELOG.md` |
| REQ-024 | D3 | No clean-machine install test performed. | NOT STARTED | `docs/portable-release.md` |
| REQ-025 | D2 | `test_separate_input_script_routes_camera_controls`; `test_reset_restores_framed_camera_pose`; `test_zoom_clamps_to_configured_limits` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-026 | D2 | `test_framing_centers_model_and_fits_bounding_box`; `test_orbit_and_pan_update_camera_targets_with_damping`; `test_open_car_package_loads_through_picker_and_is_framed` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-027 | D2 | `test_tree_data_is_nested_and_preserves_structural_kinds`; `test_tree_hides_helpers_until_toggled_and_filters_search` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-028 | D2 | `test_tree_hides_helpers_until_toggled_and_filters_search`; `test_selection_highlights_and_clear_restores_original_overlay`; `test_viewport_ray_selects_nearest_mesh_component` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-029 | D2 | `test_visibility_show_all_and_reset_restore_original_state` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-030 | D2 | `test_pending_description_shows_no_approved_data_state`; `test_approved_metadata_displays_only_component_json_values`; `test_missing_component_entry_shows_empty_data_state`; `test_reference_image_is_loaded_only_from_package_relative_path` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-031 | D1 | `test_explode_moves_assemblies_and_reset_restores_exact_transforms`; `test_explode_request_uses_smooth_tween`; headless transform restoration integration. | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt`; `docs/evidence/phase3-transform-restore.txt` |
| REQ-032 | D2 | `tests/unit/test_lesson_validator.gd` validation cases | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-033 | D2 | `test_lesson_navigation_selects_component_and_requests_camera_focus`; `test_open_car_package_loads_lessons_from_picker` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-034 | D2 | All three packages passed the final audit and package tests. | VERIFIED | [task-8-audit-open-car.txt](evidence/demo-night/task-8-audit-open-car.txt); [task-8-audit-demo-car.txt](evidence/demo-night/task-8-audit-demo-car.txt); [task-8-audit-test-assembly.txt](evidence/demo-night/task-8-audit-test-assembly.txt) |
| REQ-035 | D1 development aid | `list_engine_candidates.gd`; inspection of candidate output and curation CSV prefilled fields. | VERIFIED as a node-name keyword search aid; no component semantics assigned. | `docs/evidence/phase11-engine-candidate-report.txt`; `docs/evidence/phase11-csv-reader-check.txt` |
| REQ-036 | D1 | Curation importer fixture tests: unknown ID, blank description, blank source URL, blank approver, invalid date, node-name mismatch, duplicate row, approved-entry guard, valid import. | VERIFIED | `docs/evidence/phase9-final-tests.txt`; `docs/evidence/phase9-importer-cli.txt`; `docs/evidence/phase11-csv-rejection-messages.txt`; `docs/evidence/phase11-guide-commands.txt` |
| REQ-037 | D2 | `test_manifest_requires_a_known_content_status`; `test_package_status_has_a_visible_banner`; package load flow banner test. | VERIFIED for validator and demo package banner. | `docs/evidence/phase9-final-tests.txt`; `docs/evidence/phase9-final-package-audits.txt` |
| REQ-038 | D1; D2 | `test_focus_group_frames_isolates_and_restores_prior_visibility`; `test_empty_focus_group_does_not_change_visibility`; `test_tree_lists_focus_group_labels_and_emits_selected_id`. | VERIFIED for fixture-based populated and empty groups; open-car Engine Bay IDs remain empty for human curation. | `docs/evidence/phase9-final-tests.txt` |
| REQ-039 | D2 | `test_tree_uses_approved_display_name_and_filters_to_approved_entries`. | VERIFIED using fixture records; open-car component descriptions remain pending. | `docs/evidence/phase9-final-tests.txt` |
| REQ-040 | D3 support | Rehearsal showed open-car credits without literal Markdown markers. | VERIFIED | [OBSERVATIONS.md](evidence/demo-night/OBSERVATIONS.md) |
| REQ-041 | Derived maintainability/test-integrity constraint | `tools/check_test_integrity.ps1 -BaseRef main` compares test-function and assertion-call counts. | VERIFIED for no count decrease against main; failure branch is code-inspected, not separately induced. | `docs/evidence/phase9-test-integrity.txt` |
| REQ-042 | D2 | `test_selection_id_and_node_path_are_visible_and_id_can_be_copied`; package-selection test; windowed clipboard integration check. | VERIFIED | `docs/evidence/phase10-tests.txt`; `docs/evidence/phase10-clipboard-integration.txt` |
| REQ-043 | D1; D2 | `test_helper_mode_is_off_unless_setting_or_flag_enables_it`; visible/selected fixture exports; viewer save-dialog mode/access assertions. | VERIFIED | `docs/evidence/phase10-tests.txt`; `docs/evidence/phase10-godot-cli-help.txt` |
| REQ-044 | D1 | Engine Bay export applier tests cover valid data, unknown IDs, mismatched names, duplicate IDs, malformed rows, missing group, existing rows, and blank new rows; CLI confirms files stay unchanged after unknown-ID rejection. | VERIFIED | `docs/evidence/phase10-tests.txt`; `docs/evidence/phase10-applier-cli.txt` |
| REQ-045 | D3 | Run 27 artifact loaded open-car and a new adjacent folder using the same EXE. Windowed PNG was inspected. | VERIFIED | [task-5-artifact.txt](evidence/demo-night/task-5-artifact.txt); [task-5-gui.txt](evidence/demo-night/task-5-gui.txt) |

## CI trace links

The GitHub Actions page showed runs #1–#8 green. This is **VERIFIED by human observation**, not by a local command; the evidence note is `docs/evidence/phase12-actions-human-observation.txt`. The CI workflow runs GUT and package audits, so this observation applies to the test-based requirements covered by `scripts/run_tests.ps1`: REQ-003–REQ-010, REQ-015–REQ-016, REQ-018, REQ-025–REQ-034, REQ-036–REQ-039, REQ-040, REQ-042–REQ-044. Test-specific raw output remains in the cited local test evidence; the Actions screenshot does not show individual test totals.

REQ-022 is not satisfied by a green export job: the workflow builds a portable executable/PCK/content archive, not an installer. CI run #22 and the local smoke run verify the portable artifact and headless load. Offline installer acceptance remains **BLOCKED**. REQ-041's integrity guard is not a CI step; its verification is local only.

## Final verification run

The Phase 8 evidence contains the full GUT transcript, runner exit code, headless integration output, and direct audits for all three packages. Run summary: 57 tests, 57 passed, 1,808 assertions; runner exit code 0. The malformed-package tests intentionally emit caught error messages while passing. Package audit result: PASS for `demo-car`, `open-car`, and `test-assembly`, each with exit code 0. See `docs/evidence/phase8-tests-and-audits.txt`.

## Phase 9 verification run

GUT passed 74/74 tests with 1,884 assertions; Start and transform-restoration integration checks passed; the curation CLI imported one temporary fixture row without changing open-car; test-integrity comparison passed against `main`; package audit results were PASS for demo-car, open-car, and test-assembly. Exact commands and raw outputs are in the linked `docs/evidence/phase9-*.txt` files. Open-car curation data remains blank and the Engine Bay focus group has an empty ID list.

## Phase 10 curation tooling verification run

**VERIFIED** — GUT passed 84/84 tests with 1,929 assertions; Start and transform-restoration integration checks passed. The test-integrity guard passed at 84 test functions / 334 assert calls against main's 25 / 95. Package audits passed for demo-car, open-car, and test-assembly. The export-application CLI added two ID/name rows and populated a temporary Engine Bay fixture; a second run rejected an unknown ID with exit code 2 and left both files unchanged. A windowed Godot check confirmed the ID copy button writes the ID to the system clipboard. Exact commands and raw output are in `docs/evidence/phase10-tests.txt`, `docs/evidence/phase10-integrity.txt`, `docs/evidence/phase10-package-audits.txt`, `docs/evidence/phase10-applier-cli.txt`, and `docs/evidence/phase10-clipboard-integration.txt`.


## Phase 11 verification run

**VERIFIED** — Godot originally assigned `csv_translation` to the package and fixture CSVs. The package CSV now uses the `keep` importer override, fixture CSVs are under `.gdignore`, and after deleting the prior generated translation outputs a headless editor import recreated no translation resources or fixture CSV import sidecars. The open-car CSV remains readable by the candidate/CSV checker. **VERIFIED** — `docs/evidence/phase11-csv-import-inspection.txt`, `docs/evidence/phase11-keep-import-probe.txt`, `docs/evidence/phase11-csv-reimport.txt`, `docs/evidence/phase11-csv-reader-check.txt`.

**VERIFIED** — the current name-keyword candidate report contains 30 rows; 15 rows have a mesh, with 9,894 total triangles across those mesh rows. No semantic classification was made. **VERIFIED** — `docs/evidence/phase11-engine-candidate-report.txt`.

**VERIFIED** — the GUI curation-helper launch argument and user-argument separator were exercised; the export applier and CSV importer completed successfully against a temporary package fixture. Four rejection cases emitted the recorded messages for blank approver, malformed date, unknown ID and blank source URL. **VERIFIED** — `docs/evidence/phase11-gui-launch.txt`, `docs/evidence/phase11-user-args.txt`, `docs/evidence/phase11-guide-commands.txt`, `docs/evidence/phase11-csv-rejection-messages.txt`.

**VERIFIED** — GUT passed 84/84 tests with 1,929 assertions; Start and transform integration checks passed; the integrity guard passed with 84 test functions / 334 assert calls against main's 25 / 95. **VERIFIED** — `docs/evidence/phase11-full-tests.txt`, `docs/evidence/phase11-integrity.txt`.

## Phase 13 UI defect repair

| Requirement area | Verification | Status | Evidence |
|---|---|---|---|
| REQ-025/026 — camera and framing behavior during exploded bounds and reset | Windowed UI exercised the midpoint slider and Reset all by real pointer input; transformed bounds fit the viewport and reset restored the initial transforms. | VERIFIED for the exercised package/state | `docs/evidence/phase13-ui-1920-final4.txt`; `docs/evidence/phase13-ui-1366-final2.txt`; `docs/evidence/phase13-full-tests.txt` |
| REQ-027/028/029/030 — tree visibility, selection, visibility controls, and information state | UI runs assert selected row visibility, one-line ID/path, exact pending text, package-ready status and selection highlight; captures inspected at both sizes. | VERIFIED for the exercised package/states | `docs/evidence/phase13-ui-1920-final4.txt`; `docs/evidence/phase13-ui-1366-final2.txt`; `docs/evidence/screenshots/OBSERVATIONS.md` |
| REQ-031 — exploded view and exact restoration | Real slider drag to midpoint, bounding-box viewport check, and Reset all interaction; existing transform test and integration also passed. | VERIFIED for the exercised open-car model | `docs/evidence/phase13-ui-1920-final4.txt`; `docs/evidence/phase13-ui-1366-final2.txt`; `docs/evidence/phase13-full-tests.txt` |
| REQ-033 — lesson navigation and panel | Lesson library/step opened through UI input; layout assertions and inspected captures show no overlap at both tested resolutions. | VERIFIED for tested layouts/states | `docs/evidence/phase13-ui-1920-final4.txt`; `docs/evidence/phase13-ui-1366-final2.txt`; `docs/evidence/phase13-full-tests.txt` |
| REQ-040 — About display | About was opened/closed through its button; while open the attribution panel is visible and model hidden, then model restored on close. | VERIFIED for tested UI flow | `docs/evidence/phase13-ui-1920-final4.txt`; `docs/evidence/phase13-ui-1366-final2.txt`; `docs/evidence/phase13-full-tests.txt` |
| Hide selection coverage | Structural hide UI reports remaining visible nodes with parent-chain reasons. It does not semantically classify internal/external components. | PARTIAL | `docs/evidence/phase13-ui-1920-final4.txt`; `docs/evidence/phase13-ui-1366-final2.txt`; `docs/evidence/screenshots/DEFECTS.md` |
| Full regression run | GUT 90/90 tests, 2,086 assertions; Start transition and 526 transform restoration checks passed. | VERIFIED | `docs/evidence/phase13-full-tests.txt` |
| Test integrity | Function/assert counts compared to main; no count drop. | VERIFIED | `docs/evidence/phase13-integrity.txt` |

The visible review of 20 screenshots (10 per resolution; Engine Bay skipped because its group has no IDs) is recorded in `docs/evidence/screenshots/MANIFEST.md` and `OBSERVATIONS.md`. PNG total is 3,309,296 bytes. Still-image review cannot determine flicker or confirm z-fighting; unresolved observations are explicitly labeled in `DEFECTS.md`.


## Tutorial and Experience

| Requirement | Status | Evidence |
|---|---|---|
| REQ-046 | VERIFIED for Tutorial entry and both visible choices | docs/evidence/tutorial-capture.txt |
| REQ-047 | VERIFIED for existing package order | docs/evidence/tutorial-capture.txt |
| REQ-048 | VERIFIED for navigation and fallback; approved narration rendering UNVERIFIED | docs/evidence/tutorial-capture.txt; docs/evidence/tutorial-importer-tests.txt |
| REQ-049 | VERIFIED | docs/evidence/tutorial-capture.txt |
| REQ-050 | VERIFIED — Released Experience directly loaded the default package and kept the picker hidden. F10 opened the picker in the rehearsal. | [task-5-gui.txt](evidence/demo-night/task-5-gui.txt); [task-3-1920x1080.txt](evidence/demo-night/task-3-1920x1080.txt) |
| REQ-051 | UNVERIFIED for deployed video playback — Optional video path handling is present and step text remains available. Playback from the current portable build was not exercised. | [task-8-tests.txt](evidence/demo-night/task-8-tests.txt) |


## Course authoring verification

| Area | Status | Evidence |
|---|---|---|
| Approved course CSV validation and SRT formatting | VERIFIED for fixture data | docs/evidence/video-course-tests.txt |
| S9 same-model recording | VERIFIED at 1152x648 output | docs/evidence/video-course-recording.txt |
| S4b and S8 approved labels and model-specific steps | BLOCKED | docs/evidence/video-course-nodes.txt and docs/video-course-plan.md |
| S5–S7 course content | BLOCKED | docs/video-course-plan.md |

## Demo night verification boundary

VERIFIED: all ten presenter actions were exercised at both target sizes. The structural hide action and sample lesson are demonstrable. Semantic labels and approved maintenance instruction remain BLOCKED. [Rehearsal](evidence/demo-night/OBSERVATIONS.md) · [Final suite](evidence/demo-night/task-8-tests.txt).

## VR spike evidence

| Area | Status | Evidence |
|---|---|---|
| REQ-028 and REQ-042, controller-ray adapter and pending panel text | VERIFIED locally with a fake pose and data fixture | [GUT suite](evidence/vr-spike-tests.txt) |
| REQ-033, VR lesson handover, highlight and pointer | UNVERIFIED on headset | [Headset script](vr-test-script.md) |
| Desktop startup after opt-in XR changes | VERIFIED locally for existing tests and no-runtime fallback | [Suite](evidence/vr-spike-tests.txt), [fallback](evidence/vr-spike-fallback.txt) |
| Headset runtime, stereo and controller input | UNVERIFIED | [Environment](evidence/vr-spike-environment.txt), [headset script](vr-test-script.md) |
