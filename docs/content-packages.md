# Content package format

The viewer loads a package directly from a folder selected at runtime. Adding or replacing a package does not require rebuilding the application.

```text
<package folder>/
├── model.glb
├── components.json
├── package.json
├── LICENSE.txt
└── images/                 # optional local images
```

`model.glb`, `components.json`, and `package.json` are required. `LICENSE.txt` records the package and asset license; optional images and any other asset must also have recorded rights and provenance. Package paths are relative to the package folder. The loader uses local file access only.

`package.json` requires string fields. `approver` may be empty while approval is pending:

| Field | Meaning |
|---|---|
| `name` | Package display name |
| `version` | Package version supplied by its author |
| `source` | Origin and provenance of the package content |
| `licence` | License identifier or terms reference |
| `approver` | Approval identity; empty while pending |

`components.json` is defined by [components.schema.json](../content/components.schema.json). Its top level has `schema_version: 1` and a `components` array. Each component requires a unique `id`, a display `name`, and a `node_path` that resolves inside the loaded GLB scene. Optional fields are `parent_id`, `category`, `description`, and `source`. For a complete mapping, every node path must occur exactly once and every mapped path must resolve. `parent_id` expresses source-model assemblies. The validator rejects unknown fields and reports file and field paths for invalid values.

An empty component array is allowed for the generic, display-only demo car; it is not a complete mapping for REQ-018. Packages with component entries are accepted only when those entries cover every imported model node exactly once.

Descriptions and component mappings must be approved package content. The demo car is original generic geometry, with an intentionally empty component array; it does not represent a specific vehicle or claim technical facts.
