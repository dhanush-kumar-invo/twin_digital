# Decision 001: Godot 4 as the application engine

- **Status:** Accepted
- **Date:** 2026-12-06

## Context

The project needs a Windows training application that can run without network access. The viewer should be reusable across vehicle content packages, with a generic application engine and separately supplied content. The project uses GDScript and must remain maintainable without relying on a hosted service.

## Decision

Use Godot 4 and GDScript for the generic viewer and target a Windows export.

## Rationale

- Godot is distributed under the permissive MIT license, which fits the project’s licensing constraint.
- A Godot application can package its runtime resources for offline operation; this project does not require online services.
- Godot supports Windows exports, matching the stated deployment target.
- The engine can provide the viewer and interaction framework while vehicle-specific models and approved component data remain in swappable content packages.
- A compact engine and packaged application are appropriate for standalone training deployment. Actual performance and package size must be evaluated on the defined target hardware.

## Consequences

- Maintain license and attribution records for the engine, add-ons, tools, and shipped content.
- Keep runtime behavior independent of remote endpoints and services.
- Validate Windows export and offline operation as acceptance checks.
- Do not assume a frame-rate or package-size target until hardware and deployment constraints are defined.
