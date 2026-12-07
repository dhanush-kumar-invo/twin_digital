# Architecture

## System boundary

The product consists of a generic Godot 4 viewer and independently replaceable content packages. The viewer owns presentation and interaction. A package supplies a model and approved, package-specific labels and descriptions. Vehicle facts belong to their authoritative sources, not to generic viewer code.

The first demonstration uses an open-licensed car package. A T-90 package is a future customer handoff; no T-90 specifications or component descriptions are authored by this project without approved source data.

## Modules and implementation status

- **Application shell — partially implemented:** Main menu and viewer scenes exist. The menu handler requests a scene change; the new integration test verifies the active scene changes.
- **Package discovery and validation — partially implemented:** A user folder picker, package validator, and local GLB loader exist. End-to-end selection and display tests cover valid and malformed package flows.
- **Package content model — partially implemented:** Package name/version/source/licence/approver and versioned component records are read from JSON.
- **3D viewer — partially implemented:** A selected GLB is added to the viewer scene. Reusable camera logic provides orbit, pan, zoom clamping, reset, damping, and bounds-based auto-framing; input handling is separate. Lighting uses an ambient environment with key and fill directionals. Structural assembly explosion, exterior assembly hiding, and reset controls are implemented and covered by tests; a physical cutaway shader or section plane is not implemented.
- **Component interaction — partially implemented:** The component manager resolves package records to model nodes and owns selection, highlighting, visibility, isolation, exterior hiding, and explode transforms. The tree and viewer interact through signals. Open-car carries model-derived names and parent links with descriptions pending approval.
- **Information panel — partially implemented:** The panel displays package-provided component fields and explicit pending or missing-data states. It does not synthesize technical descriptions.
- **Lessons — partially implemented:** An optional validated `lessons.json` provides a package lesson library and step player. Steps reference component IDs; the component manager selects/highlights the node and provides its bounds so the camera focus is derived at runtime. Step titles contain only the authored lesson title and referenced model node name. Reserved media paths are ignored.
- **Build and verification — partially implemented:** A headless GUT runner, package audit CLI, transform-restoration integration check, and a GitHub Actions workflow for tests, content audits, and Windows export are configured. The GitHub Actions run and Windows export have not been observed in this review.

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
        +---- implemented: select mapped model component
                  |
                  v
             implemented: show package-provided record

Viewer controls --signals--> Component manager
        |                         |
        +---- explode slider -----+---- update reversible transforms
        +---- exterior list ------+---- change selected assembly visibility
```

All runtime inputs are local. The application does not request remote content or transmit usage data.

## Content package format

Use a self-contained directory per vehicle package, selected at runtime. The package contract is:

- Required `model.glb`, `components.json`, and `package.json` files.
- `package.json` fields `name`, `version`, `source`, `licence`, and `approver`.
- A `components.json` document using schema version 1, with records keyed by unique IDs and mapped to model nodes using `node_path`.
- Optional assembly `explode` metadata gives a direction vector and distance in model coordinate units. When omitted, the viewer derives movement from model and assembly bounds; the viewer restores captured transforms at zero explode amount.
- Optional `lessons.json` uses schema version 1 and contains lesson IDs, titles, ordered component-ID steps, optional `next_lesson_id`, and an optional reserved `media_path` per step. Every component reference must resolve within the package, lesson IDs must be unique, and next-lesson references must resolve. Camera focus is computed from the referenced component's model bounds; it is not authored as a position. Media is not loaded or played.
- `content/test-assembly` is an original CC0 package generated from primitive meshes by `tools/generate_test_assembly.gd`. It exists to verify that the same runtime loader and package auditor handle a second independent package; its labels describe only generated scene-node names.
- Optional local images. License and provenance are recorded with the package.

Validation rejects missing package files, invalid JSON, missing or wrongly typed fields, duplicate component IDs, unsupported schema versions, and component paths absent from the GLB. The viewer does not silently fill missing vehicle facts. Packages load from their selected folder without rebuilding the viewer.

## Deployment qualities

The Windows build must remain usable without a network connection, load only local packages, and disclose missing or invalid package content locally. Performance targets and supported hardware remain unspecified pending an agreed evaluation device.
