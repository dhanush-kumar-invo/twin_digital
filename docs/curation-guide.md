# Curation guide

This guide is for reviewing component IDs and entering source-backed approved
data. The helper does not identify parts or write descriptions. The operator
must use customer-approved information for every description.

## Start the curation helper

On this workstation, open PowerShell and run:

```powershell
& "C:\Users\Dhanush Kumar S\AppData\Local\Temp\vehicle-twin-godot-4.7.2\Godot_v4.7.2-stable_win64.exe" --path "C:\dev\vehicle-twin" -- --curation-helper
```

The `--` separator passes `--curation-helper` to the project as a user
argument. The GUI launch completed with exit code 0, and a headless run
confirmed the project receives the flag; outputs are in
`docs/evidence/phase11-gui-launch.txt` and
`docs/evidence/phase11-user-args.txt`.

## Choose and export visible components

1. Load the package you are reviewing with the package picker.
2. In the viewer controls, select one or more assembly rows and use
   **Hide selected assemblies** to toggle their visibility. The label names the
   action performed; it does not infer whether an assembly is internal or
   external. You can also use the component tree's eye controls to hide items
   and assemblies. Expand
   parent rows as needed. The application does not determine which nodes belong
   to an area; use your approved reference/model review to decide what to keep
   visible. The export records every mapped mesh component that remains visible
   through its own visibility and its ancestors.
3. In the helper panel, choose **Export visible components**. Pick a destination
   folder and filename in the save dialog. The UTF-8 file contains one
   `component_id<TAB>node_name` pair per line.
4. To export only the current mesh selection, choose **Export selected** instead.

## Apply an exported set to Engine Bay

In PowerShell, replace the example export path with the file you saved:

```powershell
& "C:\Users\Dhanush Kumar S\AppData\Local\Temp\vehicle-twin-godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe" --headless --path "C:\dev\vehicle-twin" --script res://tools/apply_engine_bay_export.gd -- "C:\dev\vehicle-twin\content\open-car" "C:\path\to\visible-components.txt"
```

The tool checks every ID and node name, updates the `Engine Bay` focus group,
and appends missing rows to `curation.csv` with the other fields blank. The
command was run successfully against a temporary package copy; see
`docs/evidence/phase11-guide-commands.txt`. It does not infer or add descriptions.

## Fill and import the curation CSV

Open `content/open-car/curation.csv` in a spreadsheet editor. Keep the header
row and column order intact. For each row approved for use, fill the required
`description`, `source_url`, `approver`, and `approval_date` columns from
customer-approved sources. `display_name` and `category` may be filled when
approved. Save as comma-separated UTF-8 CSV. Do not treat the node name as
evidence for a component's function.

Run the import:

```powershell
& "C:\Users\Dhanush Kumar S\AppData\Local\Temp\vehicle-twin-godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe" --headless --path "C:\dev\vehicle-twin" --script res://tools/import_curation_csv.gd -- "C:\dev\vehicle-twin\content\open-car" "C:\dev\vehicle-twin\content\open-car\curation.csv"
```

The command was run successfully against a temporary package copy using a
fixture row; see `docs/evidence/phase11-guide-commands.txt`. Existing approved
entries are rejected unless `--overwrite-approved` is explicitly added before
the package and CSV paths.

The following are the exact validation messages captured from separate real
CLI rejection runs. The line numbers and unknown ID shown are from those
fixtures:

- Blank approver: `CSV row 2: approver must not be blank.`
- Bad date: `CSV row 2: approval_date must be a real date in YYYY-MM-DD format.`
- Unknown ID: `CSV row 2: unknown component_id 'unknown-component'.`
- Blank source URL: `CSV row 2: source_url must not be blank.`

Full commands, Godot output, and exit codes are saved in
`docs/evidence/phase11-csv-rejection-messages.txt`.
