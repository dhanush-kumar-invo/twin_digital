# 3D asset specification

This format keeps vehicle package data separate from viewer code. It records the hierarchy and names supplied by the model; it does not establish that a name is an approved technical fact.

## Node names, paths, and component IDs

- Preserve every authored glTF node name and parent-child relationship. Do not rename nodes during import to make them look more descriptive.
- `node_path` is the exact Godot node path relative to the scene wrapper returned by the GLB importer. Start at the first source glTF node and use slash-separated imported node names. Do not create records for importer-only scene wrappers or helper nodes such as animation players. A node path must resolve uniquely in the imported model.
- Store one `components.json` entry per model node when the package is marked for complete mapping, including non-mesh container nodes. Copy `name` verbatim from that node's glTF name.
- Derive a stable `id` from the full root-to-node name path: lowercase ASCII, replace each run of unsupported characters with `-`, prefix with `cmp-`, and add the next numeric suffix only if normalized IDs collide. IDs are identifiers, not component descriptions.
- Record `parent_id` for every non-root entry. Set `kind` only from structure: `assembly` when the node has at least two mesh descendants or multiple direct children; otherwise `part` when the node itself has a mesh; otherwise `helper`. Do not infer kind from names.
- In the component tree, collapse a meshless node with exactly one child into that child. This affects presentation only; keep both nodes and their component records in the package for completeness validation.
- Set descriptions to `pending approval` until an authorized source and approver provide approved text. Do not infer descriptions from geometry or node names.
- Optional `category`, `reference_image`, `approver`, and `approval_date` values belong in `components.json` and must come from approved content. Reference images use safe package-relative paths; approval dates use `YYYY-MM-DD`.
- An assembly may include an optional `explode` object with a nonzero three-number `direction` vector and positive `distance`. The direction is expressed in the model's coordinate space; distance uses the model's units. If omitted, the viewer derives an outward direction from the assembly's mesh bounds relative to the whole-model bounds and derives distance as 12% of the model bounds diagonal. A bounds-centered assembly uses a deterministic world-up fallback. This movement is a structural visualization and does not describe component function.

## Units and scale

Use glTF's metric convention: one model unit represents one metre. Preserve authored node translation, rotation, and scale values when loading. Do not apply arbitrary per-package scale corrections or treat a model's visual dimensions as verified real-world measurements. Record any authorized scale conversion explicitly in package provenance before applying it.

## Pivots and transforms

Preserve the authored origin and local transform of every node. Do not recenter meshes independently of their node origins. For a movable component, its authoring pivot should be placed at the real or approved articulation axis (for example, a hinge or axle); the customer or asset author must confirm pivot placement. The viewer may orbit the camera but must not rewrite model transforms as part of loading.

## Assemblies

Express an assembly as a parent node and its child nodes in the glTF hierarchy. Mirror that relationship in `components.json` with `parent_id`. Keep a mesh on its own node when it must be independently hidden or isolated. Avoid flattening a parent assembly into a single fused mesh. Do not manufacture assembly groupings from physical assumptions; use groups present in the source model or groups approved by the content author.

## Open questions

- Per-component and per-model polygon budgets: **open** until evaluation hardware and representative content are defined.
- Target frame rate and frame-time budget: **open** until evaluation hardware and display conditions are defined.
- Customer-approved pivot conventions and any required unit conversion: **open** pending the T-90 asset handoff and its authoring documentation.
- Whether customer assemblies need authored explode vectors/distances or can use the structural default: **open** pending review with representative approved content.
