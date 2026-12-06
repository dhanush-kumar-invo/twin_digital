# Project state

## Resume point

- Current phase: Phase 0 (CI), local verification complete; branch push is pending. **UNVERIFIED** — no workflow run has been observed.
- Last completed step: the overnight brief was copied verbatim; permissions were approved; the repository was moved from a stale merge state to branch `overnight-build` based on `main` while preserving the index and working-tree diffs. Step 0 setup was committed as `184820f48852f592cd61ec612fe1844bf56dfcae`. **VERIFIED** — see `docs/evidence/permissions.txt`, `docs/evidence/step0-branch.txt`, and the commit.
- Next step: commit Phase 0 evidence and push `overnight-build`; record the workflow result as unverified because `gh` is absent and no approved GitHub read interface is available. **UNVERIFIED**.
- Open blockers: `gh` is not installed. **BLOCKED** — GitHub Actions run logs cannot be read with the approved local tooling; workflow execution can only be reported as unverified unless an allowed GitHub read tool becomes available.

Updated: 2026-12-07

## Current baseline

- Godot 4.7.2 project for an offline generic vehicle viewer with swappable local packages.
- `content/demo-car` is the display-only demo package; `content/open-car` contains the Miata GLB, attribution, and model-derived component mappings.
- Package loading, structural component classification, a data-driven information panel, a damped camera controller, component tree, manager-mediated selection and visibility, and assembly isolation are present. `content/open-car` currently classifies as 10 assemblies, 249 parts, and 267 helpers. The latest local GUT suite reports 32/32 tests passing with 1,704 assertions, followed by a passing Start scene-transition check. CI has not been run.
- `docs/requirements.md` remains marked Draft because the PDS wording source has not been confirmed as the original PDF.

## Current work

Component `kind` validation from node structure, single-child meshless wrapper collapse in the component tree, the components.json-driven information panel, measurement tooling, tests, and traceability are implemented. No exploded view, lessons, or video features are in scope.

`docs/performance.md` records headless load measurements for both packages, a strictly windowed `gl_compatibility` baseline, and a windowed open-car run explicitly forced onto `AMD Radeon(TM) Graphics` with Godot 4.7.2 `--rendering-method forward_plus --gpu-index 1` (Vulkan). The AMD run captured 10 seconds idle and 10 seconds scripted orbit, callback frame intervals, draw calls, primitives, adapter identity, and Godot static-memory counters. Godot did not expose whole-process RSS/private bytes through the captured monitors; those were not measured separately. The `Performance.TIME_PROCESS` averages exceed the callback interval averages; the cause could not be determined, so those monitor figures are documented as unreliable. A Windows per-application Power saving preference was tried with the OpenGL executable but selected the NVIDIA GPU; that temporary preference was removed. No optimization was performed.

## Verification note

Inspecting or editing the GitHub Actions workflow does not establish that CI has executed. Report CI status as unrun unless a workflow result is directly available.

The workflow checks out submodules recursively. Its test script performs `godot --headless --editor --path <project> --quit` before launching GUT, so local GLB imports (including embedded textures) are generated before test execution. The workflow itself has not been run in this task.
