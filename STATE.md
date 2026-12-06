# Project state

Updated: 2026-12-06

## Current baseline

- Godot 4.7.2 project for an offline generic vehicle viewer with swappable local packages.
- `content/demo-car` is the display-only demo package; `content/open-car` contains the Miata GLB, attribution, and model-derived component mappings.
- Package loading, a damped camera controller, component tree, manager-mediated selection and visibility, and assembly isolation are present. The latest local GUT suite reports 25/25 tests passing with 1,669 assertions, followed by a passing Start scene-transition check. CI has not been run.
- `docs/requirements.md` remains marked Draft because the PDS wording source has not been confirmed as the original PDF.

## Current work

Component `kind` validation, a navigable/filterable component tree, selection and visibility state, assembly isolation/restore, tests, and traceability are implemented. No information panel, training, or video features are in scope.

## Verification note

Inspecting or editing the GitHub Actions workflow does not establish that CI has executed. Report CI status as unrun unless a workflow result is directly available.

The workflow checks out submodules recursively. Its test script performs `godot --headless --editor --path <project> --quit` before launching GUT, so local GLB imports (including embedded textures) are generated before test execution. The workflow itself has not been run in this task.
