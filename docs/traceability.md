# Test traceability

**PDS 36 mapping status:** Draft. Requirement mappings use the supplied wording in `context.md`; the source is not confirmed as the original PDF page. A requirement can be VERIFIED locally while customer T-90 content or release acceptance remains outstanding.

## Deliverable coverage matrix

| PDS deliverable | Requirements covering it | Coverage status |
|---|---|---|
| D1 — “Interactive 3D system depicting all internal components of the T-90 tank.” | REQ-003, REQ-004, REQ-005, REQ-006, REQ-008, REQ-009, REQ-013, REQ-014, REQ-016, REQ-017, REQ-018, REQ-031 | Covered by requirements. |
| D2 — “User friendly software module allowing trainees to interact with internal parts.” | REQ-001, REQ-002, REQ-003, REQ-008, REQ-009, REQ-010, REQ-013, REQ-014, REQ-015, REQ-017, REQ-025, REQ-026, REQ-027, REQ-028, REQ-029, REQ-030, REQ-032, REQ-033, REQ-034 | Covered by requirements. |
| D3 — “Technical documentation and software installers for deployment across training institutes.” | REQ-019, REQ-020, REQ-021, REQ-022, REQ-023, REQ-024 | Requirements assigned; implementation and verification status appears below. |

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
| REQ-008 | D1; D2 | `test_selecting_valid_package_displays_model_and_name`; `test_open_car_package_loads_through_picker_and_is_framed` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-009 | D1; D2 | Auditor fixtures cover mapping mismatch, but no test verifies both missing-file and unresolved-node-path messages in the application flow. | NOT STARTED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-010 | D2 | `test_failed_package_load_keeps_previously_loaded_model` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-011 | Derived constraint — defence deployment may use disconnected systems; privacy rules prohibit telemetry. | Static/runtime observations exist, but no offline-disabled-network workflow test was run. | UNVERIFIED | `docs/evidence/phase6-static-network-scan.txt`; `docs/evidence/phase6-runtime-network-check.txt` |
| REQ-012 | Derived constraint — institute deployment requires authorized assets and recorded rights. | `docs/licences.md`; evidence contains unresolved provenance and licence items. | PARTIAL | `docs/licences.md`; `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-013 | D1; D2 | Source inspection plus package-derived content tests; no vehicle-specific fact tokens found in generic runtime scripts. | VERIFIED by inspection/test | `docs/evidence/phase8-generic-boundary-inspection.txt`; `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-014 | D1; D2 | Windowed open-car measurements on development-machine GPUs; evaluation hardware and thresholds remain undefined. | UNVERIFIED | `docs/performance.md`; `docs/evidence/phase1-nvidia-run.txt`; `docs/evidence/phase1-amd-run.txt` |
| REQ-015 | D2 | `test_malformed_package_shows_local_error` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-016 | D1 | `test_exterior_toggle_hides_selected_top_level_assembly_and_restores_visibility`; hide/restore tested, physical cutaway is not implemented. | VERIFIED for stated hide/restore behavior | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-017 | D1; D2 | `test_isolation_and_restore_preserve_visibility` | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-018 | D1 | `test_open_car_package_loads_with_complete_component_mapping`; completeness fixture tests; all three package CLI audits. This verifies the mechanism, not customer component approval. | VERIFIED — mechanism; approval pending | `docs/evidence/phase8-tests-and-audits.txt`; `docs/evidence/phase2-open-car-audit.txt`; `docs/evidence/phase2-demo-car-audit.txt` |
| REQ-019 | D3 — “Technical documentation and software installers for deployment across training institutes.” | DRAFT user guide inspection; deployment release acceptance remains open. | PARTIAL | `docs/user-guide.md`; `docs/evidence/phase6-doc-review.txt` |
| REQ-020 | D3 | DRAFT instructor guide exists; no administrator guide is present. | PARTIAL | `docs/instructor-guide.md`; `docs/evidence/phase6-doc-review.txt` |
| REQ-021 | D3 | DRAFT technical guide inspection; release review remains open. | PARTIAL | `docs/technical-guide.md`; `docs/evidence/phase6-doc-review.txt` |
| REQ-022 | D3 | Windows export command failed because matching Godot 4.7.2 templates are absent; installer not built. | BLOCKED | `docs/evidence/phase7-export-attempt.txt`; `docs/evidence/phase7-release-check.txt`; `docs/portable-release.md` |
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
| REQ-034 | D2 | `test_every_content_package_loads_and_passes_the_asset_auditor`; direct CLI audits for all package folders. | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |

## Final verification run

The Phase 8 evidence contains the full GUT transcript, runner exit code, headless integration output, and direct audits for all three packages. Run summary: 57 tests, 57 passed, 1,808 assertions; runner exit code 0. The malformed-package tests intentionally emit caught error messages while passing. Package audit result: PASS for `demo-car`, `open-car`, and `test-assembly`, each with exit code 0. See `docs/evidence/phase8-tests-and-audits.txt`.
