# Test traceability

**PDS 36 mapping status:** Draft. The requirements map to the supplied wording in `context.md`; its source is not confirmed as the original PDF page. The requirement-to-deliverable mappings should be checked against that page before this baseline is finalized.

## Deliverable coverage matrix

| PDS deliverable | Requirements covering it | Coverage status |
|---|---|---|
| D1 — “Interactive 3D system depicting all internal components of the T-90 tank.” | REQ-003, REQ-004, REQ-005, REQ-006, REQ-008, REQ-009, REQ-013, REQ-014, REQ-016, REQ-017, REQ-018, REQ-031 | Covered by requirements. |
| D2 — “User friendly software module allowing trainees to interact with internal parts.” | REQ-001, REQ-002, REQ-003, REQ-008, REQ-009, REQ-010, REQ-013, REQ-014, REQ-015, REQ-017, REQ-025, REQ-026, REQ-027, REQ-028, REQ-029, REQ-030, REQ-032, REQ-033, REQ-034 | Covered by requirements. |
| D3 — “Technical documentation and software installers for deployment across training institutes.” | REQ-019, REQ-020, REQ-021, REQ-022, REQ-023, REQ-024 | Covered by requirements. All D3 requirements are not started. |

No D1–D3 deliverable currently lacks an assigned requirement. “Covered by requirements” indicates trace links exist; it does not mean implementation or acceptance is complete. REQ-007, REQ-011, and REQ-012 are derived constraints, not PDS deliverables.

## Requirement verification status

`Passing` appears only where a test exercises the stated observable condition. Newly added D1 and D3 requirements are all `Not started`.

| Requirement | PDS 36 reference / derived from | Test | Coverage | Status |
|---|---|---|---|---|
| REQ-001 | D2 — “User friendly software module allowing trainees to interact with internal parts.” (supporting access to the module) | `tests/integration/start_button_transition.gd` | Presses Start and verifies the active scene becomes the viewer scene. | Passing |
| REQ-002 | D2 — “User friendly software module allowing trainees to interact with internal parts.” | `test_viewer_has_a_folder_picker_for_runtime_packages` | Verifies directory mode and selection signal connections. | Passing |
| REQ-003 | D1 — “Interactive 3D system depicting all internal components of the T-90 tank.” (valid component mapping data); D2 — “User friendly software module allowing trainees to interact with internal parts.” | `test_valid_components_and_manifest_are_accepted`; `test_unknown_component_kind_is_rejected`; `test_component_kinds_follow_mesh_descendants_and_child_count`; `test_open_car_package_loads_with_complete_component_mapping` | Valid data is accepted, invalid kinds and model-kind mismatches are rejected, and open-car entries match the structural classifier. | Passing |
| REQ-004 | D1 — “Interactive 3D system depicting all internal components of the T-90 tank.” (component mapping integrity) | `test_missing_required_fields_fail_with_field_names` | Missing required fields are rejected and named. | Passing |
| REQ-005 | D1 — “Interactive 3D system depicting all internal components of the T-90 tank.” (component mapping integrity) | `test_duplicate_component_ids_fail_with_both_locations` | Duplicate IDs are rejected and identified. | Passing |
| REQ-006 | D1 — “Interactive 3D system depicting all internal components of the T-90 tank.” (component mapping integrity) | `test_bad_json_field_types_fail_clearly` | Invalid JSON value types are rejected with expected/actual type messages. | Passing |
| REQ-007 | **Derived constraint; no direct deliverable mapping.** Customer T-90 content is expected later; the car package enables development before that handoff. | `test_demo_package_loads_from_its_folder` | Demo folder validates and produces a model node. | Passing |
| REQ-008 | D1 — “Interactive 3D system depicting all internal components of the T-90 tank.”; D2 — “User friendly software module allowing trainees to interact with internal parts.” | `test_selecting_valid_package_displays_model_and_name`; `test_open_car_package_loads_through_picker_and_is_framed` | Runtime folder handler adds the demo and open-car models and displays each name/version without rebuild. | Passing |
| REQ-009 | D1 — “Interactive 3D system depicting all internal components of the T-90 tank.” (complete model/component mapping); D2 — “User friendly software module allowing trainees to interact with internal parts.” | None | Missing-file and unresolved-node-path cases have not both been exercised. | Not started |
| REQ-010 | D2 — “User friendly software module allowing trainees to interact with internal parts.” | `test_failed_package_load_keeps_previously_loaded_model` | After the malformed package fails, the already loaded model remains in ModelSlot. | Passing |
| REQ-011 | **Derived constraint; no direct deliverable mapping.** Offline operation supports defence training on isolated/disconnected systems; project privacy rules prohibit telemetry. | None | No offline demonstration or automated network/telemetry verification. | Not started |
| REQ-012 | **Derived constraint; no direct deliverable mapping.** Defence institute deployment requires authorized assets with documented provenance and compatible usage rights. | None | Full dependency and content provenance inspection is pending. | Not started |
| REQ-013 | D1 — “Interactive 3D system depicting all internal components of the T-90 tank.”; D2 — “User friendly software module allowing trainees to interact with internal parts.” | None | Generic/content boundary inspection has not been recorded as verification. | Not started |
| REQ-014 | D1 — “Interactive 3D system depicting all internal components of the T-90 tank.”; D2 — “User friendly software module allowing trainees to interact with internal parts.” | `tools/measure_packages.ps1`; `tools/measure_open_car_windowed.ps1`; `tools/measure_package.gd`; `docs/evidence/phase1-nvidia-run.txt`; `docs/evidence/phase1-amd-run.txt` | Open-car idle/orbit measurements were captured with Godot's OpenGL Compatibility renderer on both adapters, with VSync disabled and no frame cap. These development-machine measurements do not establish acceptance on evaluation hardware. | **UNVERIFIED** — agreed evaluation hardware and approved thresholds are not defined. |
| REQ-015 | D2 — “User friendly software module allowing trainees to interact with internal parts.” | `test_malformed_package_shows_local_error` | Malformed package selection displays an error naming package.json and invalid JSON. | Passing |
| REQ-016 | D1 — “Interactive 3D system depicting all internal components of the T-90 tank.” | `tests/unit/test_component_manager.gd`: `test_exterior_toggle_hides_selected_top_level_assembly_and_restores_visibility`; `tests/unit/test_exterior_controls.gd`; `docs/evidence/phase3-tests.txt` | The user-selected top-level assembly is hidden by the exterior toggle, prior visibility is restored, and Reset all restores the package's initial visibility. This verifies exterior hiding; a cutaway view is not implemented. | **VERIFIED** — exterior hiding tested; cutaway is not implemented. |
| REQ-017 | D1 — “Interactive 3D system depicting all internal components of the T-90 tank.”; D2 — “User friendly software module allowing trainees to interact with internal parts.” | `tests/unit/test_component_manager.gd`: `test_isolation_and_restore_preserve_visibility` | Selected assembly and descendants remain visible while siblings are hidden; restore reinstates the prior visibility state. | Passing |
| REQ-018 | D1 — “Interactive 3D system depicting all internal components of the T-90 tank.” | `test_open_car_package_passes_validator`; `test_open_car_package_loads_with_complete_component_mapping`; `tests/unit/test_package_auditor.gd`: completeness, unresolved-entry, duplicate-ID, and missing-image tests; `tools/audit_package.gd`; `docs/evidence/phase2-demo-car-audit.txt`; `docs/evidence/phase2-open-car-audit.txt` | The auditor checks model/data path coverage in both directions and reports duplicate IDs, missing images, triangle counts, missing approvers, and pending descriptions. Open-car entries remain unapproved (`pending approval`, empty approver); verification covers the mechanism, not the truth or approval of component identities. | **VERIFIED (mechanism); UNVERIFIED (customer content approval pending)** |
| REQ-019 | D3 — “Technical documentation and software installers for deployment across training institutes.” | None | Trainee user guide not created or inspected. | Not started |
| REQ-020 | D3 — “Technical documentation and software installers for deployment across training institutes.” | None | Instructor and administrator guides not created or inspected. | Not started |
| REQ-021 | D3 — “Technical documentation and software installers for deployment across training institutes.” | None | Deployment technical guide not created or inspected. | Not started |
| REQ-022 | D3 — “Technical documentation and software installers for deployment across training institutes.” | None | Offline Windows installer not built or demonstrated. | Not started |
| REQ-023 | D3 — “Technical documentation and software installers for deployment across training institutes.” | None | Versioned installer release not inspected. | Not started |
| REQ-024 | D3 — “Technical documentation and software installers for deployment across training institutes.” | None | Clean-machine installation demonstration not performed. | Not started |
| REQ-025 | D2 — “User friendly software module allowing trainees to interact with internal parts.” | `tests/unit/test_model_camera.gd`: `test_separate_input_script_routes_camera_controls`, `test_reset_restores_framed_camera_pose`, `test_zoom_clamps_to_configured_limits` | Exercises separate input routing, orbit, pan, zoom, reset, and both zoom limits. | Passing |
| REQ-026 | D2 — “User friendly software module allowing trainees to interact with internal parts.” | `tests/unit/test_model_camera.gd`: `test_framing_centers_model_and_fits_bounding_box`, `test_orbit_and_pan_update_camera_targets_with_damping`; `test_open_car_package_loads_through_picker_and_is_framed` | Checks bounds-based framing and fit distance, camera convergence, and automatic framing when the open-car package loads. | Passing |
| REQ-027 | D2 — “User friendly software module allowing trainees to interact with internal parts.” | `tests/unit/test_component_manager.gd`: `test_tree_data_is_nested_and_preserves_structural_kinds`; `test_tree_hides_helpers_until_toggled_and_filters_search` | Confirms single-child meshless wrapper collapse, nested tree items, branch collapse/expand, default helper filtering, helper toggle, and search retaining matching branches. | Passing |
| REQ-028 | D2 — “User friendly software module allowing trainees to interact with internal parts.” | `tests/unit/test_component_manager.gd`: `test_tree_hides_helpers_until_toggled_and_filters_search`; `test_selection_highlights_and_clear_restores_original_overlay`; `test_viewport_ray_selects_nearest_mesh_component` | Confirms ray selection, tree-click selection, bidirectional manager/tree synchronization, highlight application, and restoration of the prior overlay on clear or selection change. | Passing |
| REQ-029 | D2 — “User friendly software module allowing trainees to interact with internal parts.” | `tests/unit/test_component_manager.gd`: `test_visibility_show_all_and_reset_restore_original_state` | Confirms part and assembly visibility changes, show all, reset restoration, and refusal to toggle helper nodes. | Passing |
| REQ-030 | D2 — “User friendly software module allowing trainees to interact with internal parts.” | `tests/unit/test_component_info_panel.gd`: pending, approved, missing-entry, and reference-image tests; `test_selecting_component_updates_information_panel_from_package_record` | Panel values match package records; “No approved data” and “No component data available” states are explicit; optional local image display is covered. | Passing |
| REQ-031 | D1 — “Interactive 3D system depicting all internal components of the T-90 tank.” | `tests/unit/test_content_package_validator.gd`: explode metadata tests; `tests/unit/test_component_manager.gd`: explode movement, tween, and exact reset tests; `tests/integration/explode_transform_restore.gd`; `docs/evidence/phase3-tests.txt`; `docs/evidence/phase3-transform-restore.txt` | Custom direction/distance metadata is validated; default structural movement is animated; all mapped transforms return within the integration test's 0.00001-unit tolerance. | **VERIFIED** — see GUT and headless transform evidence. |
| REQ-032 | D2 — “User friendly software module allowing trainees to interact with internal parts.” | `tests/unit/test_lesson_validator.gd`; `content/lessons.schema.json`; `core/lesson_validator.gd`; `docs/evidence/phase4-tests.txt` | Lesson IDs, step component IDs, next lesson IDs, and safe reserved media paths are validated; media paths are not consumed by the viewer. | **VERIFIED** — GUT checks valid data and required validation failures. |
| REQ-033 | D2 — “User friendly software module allowing trainees to interact with internal parts.” | `tests/unit/test_lesson_library.gd`; `tests/unit/test_component_manager.gd`: component focus bounds; `tests/unit/test_viewer_package_flow.gd`: package lesson load and camera focus; `docs/evidence/phase4-tests.txt` | The open-car package loads its lessons into the library; step navigation selects the component and requests camera focus from its subtree bounds; the existing information panel displays package data and pending state. Camera focus is derived at runtime, not authored. | **VERIFIED** — GUT passes lesson navigation and package-to-camera focus checks. |
| REQ-034 | D2 — “User friendly software module allowing trainees to interact with internal parts.” | `tests/unit/test_content_package_inventory.gd`; `docs/evidence/phase5-tests.txt`; `docs/evidence/phase5-no-app-diff.txt` | The automated test discovers every package folder containing `package.json`, loads it through `ContentPackageLoader`, and runs `ContentPackageAuditor`; the test-assembly package uses the same runtime path and required no package-specific application script change. | **VERIFIED** — see package inventory test and application diff evidence. |

## Existing test inventory

The current GUT suite contains the validator, package-flow, and camera unit tests; the Start transition check runs separately as a headless SceneTree integration test.

1. `test_menu_start_action_is_wired_to_loadable_viewer`
2. `test_viewer_has_a_folder_picker_for_runtime_packages`
3. `test_valid_components_and_manifest_are_accepted`
4. `test_missing_required_fields_fail_with_field_names`
5. `test_duplicate_component_ids_fail_with_both_locations`
6. `test_bad_json_field_types_fail_clearly`
7. `test_demo_package_loads_from_its_folder`
8. `test_open_car_package_passes_validator`
9. `test_selecting_valid_package_displays_model_and_name`
10. `test_malformed_package_shows_local_error`
11. `test_failed_package_load_keeps_previously_loaded_model`
12. `test_open_car_package_loads_with_complete_component_mapping`
13. `test_open_car_package_loads_through_picker_and_is_framed`
14. `test_framing_centers_model_and_fits_bounding_box`
15. `test_reset_restores_framed_camera_pose`
16. `test_zoom_clamps_to_configured_limits`
17. `test_orbit_and_pan_update_camera_targets_with_damping`
18. `test_separate_input_script_routes_camera_controls`
19. `start_button_transition.gd` (headless integration test)
20. `test_tree_data_is_nested_and_preserves_structural_kinds`
21. `test_tree_hides_helpers_until_toggled_and_filters_search`
22. `test_selection_highlights_and_clear_restores_original_overlay`
23. `test_visibility_show_all_and_reset_restore_original_state`
24. `test_isolation_and_restore_preserve_visibility`
25. `test_viewport_ray_selects_nearest_mesh_component`
26. `test_component_kinds_follow_mesh_descendants_and_child_count`
27. `test_component_optional_metadata_types_and_paths_are_validated`
28. `test_pending_description_shows_no_approved_data_state`
29. `test_approved_metadata_displays_only_component_json_values`
30. `test_missing_component_entry_shows_empty_data_state`
31. `test_reference_image_is_loaded_only_from_package_relative_path`
32. `test_selecting_component_updates_information_panel_from_package_record`
