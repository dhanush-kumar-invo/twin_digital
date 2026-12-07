# Curation helper

The curation helper is disabled by default. Enable it by setting
`vehicle_twin/curation_helper_mode=true` in `project.godot`, or pass the user
argument `--curation-helper` after Godot's `--` argument separator. The helper
panel offers **Export visible components** and **Export selected**. Each action
opens a save dialog; the resulting UTF-8 text file contains one row per line in
`component_id<TAB>node_name` form. Visible export includes mapped mesh nodes
whose node and ancestors are visible. Selected export includes the selected
mapped mesh node.

Apply an export to a package with:

```text
godot --headless --path . --script res://tools/apply_engine_bay_export.gd -- <package-folder> <export.txt>
```

The tool validates every exported ID and node name before updating
`components.json` and `curation.csv`. It replaces the `Engine Bay` focus group's
ID list and appends missing CSV rows with all curation fields blank. It does not
create or edit component descriptions.
