# Instructor guide — DRAFT

This draft describes existing verified classroom-facing behavior only. It does not provide a content authoring or approval workflow.

## Running a local demonstration

Start the application, open the viewer, and select a package folder using the viewer's folder picker. Package files are loaded from that local folder. A valid package displays its model; a malformed selection produces a local error, and the prior model remains visible after a failed load. Evidence: `tests/unit/test_viewer_package_flow.gd`, `docs/evidence/phase5-tests.txt`.

Use the camera controls and component tree to inspect the hierarchy. Tree and viewport selection synchronize. Visibility toggles and assembly isolation affect the displayed model; reset/show-all controls restore tracked visibility. The assembly explode control is reversible. Evidence: `tests/unit/test_component_manager.gd`, `tests/unit/test_component_tree.gd`, `docs/evidence/phase3-tests.txt`.

Packages may include lessons. The library/player navigates ordered component references and focuses the camera on each selected component. Reserved media paths are not played. Evidence: `tests/unit/test_lesson_library.gd`, `docs/evidence/phase4-tests.txt`.

## Content approval status

The information panel reads approved or pending metadata from `components.json`. Pending descriptions appear as **No approved data**. Do not present pending records as approved training facts. No in-application content authoring, instructor annotation, or approval workflow is verified. The Miata asset audit also notes that model names do not independently establish mechanical identity; see `docs/asset-audit-miata.md`.

## Limits

The included car content is a demonstration package, not T-90 training content. The T-90 model and authorized technical data must be supplied and approved by the customer. A physical cutaway plane is not implemented. Performance acceptance limits remain open pending target hardware (`docs/performance.md`).
