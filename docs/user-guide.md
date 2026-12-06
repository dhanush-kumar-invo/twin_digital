# User guide — DRAFT

This guide describes only locally verified features. It is a draft for review, not a release manual.

## Start and load a package

1. Launch the application and choose **Start**. The verified transition opens the viewer scene (`docs/evidence/phase5-runner.txt`).
2. Use the viewer's folder picker to choose a package directory containing `model.glb`, `components.json`, and `package.json`.
3. The viewer displays a valid package model and its package name. A malformed package reports a local error; a failed load retains the previously loaded model. These flows are exercised by `tests/unit/test_viewer_package_flow.gd` and `docs/evidence/phase5-tests.txt`.

The included packages are under `content/`. Component descriptions in the open-car package remain pending approval; the information panel shows **No approved data** rather than composing a description. The panel reads fields from the selected package record only (`tests/unit/test_component_info_panel.gd`, `docs/evidence/phase5-tests.txt`).

## Inspect the model

The camera supports orbit, pan, zoom, reset, damping and automatic framing from loaded model bounds. Use the on-screen control hints in the viewer; reset returns to the framed camera pose. Camera behavior and clamping are covered by `tests/unit/test_model_camera.gd` and `docs/evidence/phase5-tests.txt`.

The component tree supports expand/collapse, name filtering, helper visibility, selection and visibility controls. Selection can come from the tree or viewport and is shared through the component manager. **Show all** restores mapped component visibility; **Reset** restores the tracked state. Assembly isolation can be restored. These behaviors are covered by `tests/unit/test_component_manager.gd` and `tests/unit/test_component_tree.gd`.

Structural explode and exterior assembly visibility controls are available. Use Reset all to restore the original visibility and transforms. A physical section plane/cutaway shader is not implemented. Evidence: `docs/evidence/phase3-tests.txt` and `docs/evidence/phase3-transform-restore.txt`.

## Lessons

Packages with valid `lessons.json` can show a lesson library and step player. Steps select a referenced component and focus the camera using its bounds. Lesson media is not loaded or played. Evidence: `docs/evidence/phase4-tests.txt`.
