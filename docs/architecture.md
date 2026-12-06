# Architecture

## System boundary

The product consists of a generic Godot 4 viewer and independently replaceable content packages. The viewer owns presentation and interaction. A package supplies a model and approved, package-specific labels and descriptions. Vehicle facts belong to their authoritative sources, not to generic viewer code.

The first demonstration uses an open-licensed car package. A T-90 package is a future customer handoff; no T-90 specifications or component descriptions are authored by this project without approved source data.

## Modules and implementation status

- **Application shell — partially implemented:** Main menu and viewer scenes exist. The menu handler requests a scene change; the new integration test verifies the active scene changes.
- **Package discovery and validation — partially implemented:** A user folder picker, package validator, and local GLB loader exist. End-to-end selection and display tests cover valid and malformed package flows.
- **Package content model — partially implemented:** Package name/version/source/licence/approver and versioned component records are read from JSON.
- **3D viewer — partially implemented:** A selected GLB is added to the viewer scene. Reusable camera logic provides orbit, pan, zoom clamping, reset, damping, and bounds-based auto-framing; input handling is separate. Lighting uses an ambient environment with key and fill directionals. Component selection and section/cutaway controls are not implemented.
- **Component interaction — planned:** Selecting a model node and resolving it to a component record is not implemented as a trainee interaction. Open-car carries model-derived names and parent links with descriptions pending approval.
- **Information panel — planned:** Displaying selected component details is not implemented.
- **Build and verification — partially implemented:** A headless GUT runner and a GitHub Actions workflow for tests and Windows export are configured. The CI workflow and Windows export have not been run in this review.

## Data flow

```text
Local content package
        |
        v
Package discovery and validation
        |
        +---- invalid -> local error message
        |
        v
Viewer loads model and component records
        |
        +---- implemented: model appears in viewer
        |
        +---- planned: select mapped model component
                  |
                  v
             planned: show approved record
```

All runtime inputs are local. The application does not request remote content or transmit usage data.

## Content package format

Use a self-contained directory per vehicle package, selected at runtime. The package contract is:

- Required `model.glb`, `components.json`, and `package.json` files.
- `package.json` fields `name`, `version`, `source`, `licence`, and `approver`.
- A `components.json` document using schema version 1, with records keyed by unique IDs and mapped to model nodes using `node_path`.
- Optional local images. License and provenance are recorded with the package.

Validation rejects missing package files, invalid JSON, missing or wrongly typed fields, duplicate component IDs, unsupported schema versions, and component paths absent from the GLB. The viewer does not silently fill missing vehicle facts. Packages load from their selected folder without rebuilding the viewer.

## Deployment qualities

The Windows build must remain usable without a network connection, load only local packages, and disclose missing or invalid package content locally. Performance targets and supported hardware remain unspecified pending an agreed evaluation device.
