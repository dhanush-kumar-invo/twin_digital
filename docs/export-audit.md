# Windows export and generated-file audit

## Export preset

`Windows Desktop` uses `export_filter="all_resources"` and excludes
`docs/*,tests/*,tools/*,addons/*,vendor/*,scripts/*,incoming/*,build/*`.
The filtered pack was produced with the command recorded in
`docs/evidence/phase14-export-final.txt`. It exited 0 and wrote
`build/windows/VehicleTrainingViewer.pck` (16,690,740 bytes).

The pack log lists 74 stored resources: 24 under `content/`, 8 under `core/`,
2 under `scenes/`, 14 under `ui/`, 8 under `viewer/`, 17 under `.godot/`, and
`project.binary`. There were zero stored resource paths under `docs/`,
`tests/`, `tools/`, `addons/`, `vendor/`, `scripts/`, or `incoming/`. This
excludes screenshot PNGs, docs/evidence, tests and fixture CSVs, tools, and the
GUT addon. The pack contains package metadata and imported resource artifacts;
the log has no raw `model.glb` paths. The adjacent-folder runtime check is
therefore the relevant loadability check for full packages. The fixture folder
has nine CSV files (1,782 bytes), none stored; `content/open-car/curation.csv`
(3,701 bytes) is a package data resource and is stored.

For source-size context (not a claim about compressed PCK entry sizes), the
source content folders occupy 33,113,191 bytes: demo-car 8,761 bytes,
open-car 32,817,069 bytes, and test-assembly 287,361 bytes. At measurement,
the excluded source folders occupied: docs (including screenshots/evidence,
excluding regenerated `.import` sidecars and the size report itself)
13,643,733 bytes; tests 73,806 bytes, including 1,799 bytes in fixtures; tools
112,990 bytes; addons 2,545,856 bytes; vendor/GUT 6,692,985 bytes; incoming
32,540,750 bytes; and scripts 2,062 bytes. Source file counts and byte totals
are in `docs/evidence/phase14-export-content-sizes.txt`.

The final export log recorded duplicate-UID warnings while the verification
copy was under `build/windows/open-car`. That generated copy has since been
moved outside the repository to `C:\dev\twin-runtime-test\open-car`; a fresh
headless editor scan after the move reported zero duplicate-UID warnings. No
excluded source category was stored in the PCK. An earlier filtered trial was
21,599,988 bytes, versus 16,690,740 bytes for the final export. The two logs
list the same 74 resource paths; the size difference's cause is **UNKNOWN**.
See `docs/pck-size-investigation.md` and its evidence.

## Runtime-selected packages

The package picker uses a filesystem folder dialog and passes the selected
directory to `ContentPackageLoader`. A copy of `content/open-car` placed outside
the project was loaded by the same loader through
`tools/verify_external_package.gd`; exact output is in
`docs/evidence/phase15-external-package.txt`. This verifies the loader with an
external package in the editor project process. The exported Windows
executable could not be produced locally because the Godot 4.7.2 Windows
debug and release export templates are not installed, so the packaged
executable's runtime behavior remains **UNVERIFIED** here.

## Generated PNG import data

All `*.png.import` files are ignored; `.godot/` already ignores Godot's
imported cache. `tools/clean_generated_assets.py` removed 70 PNG sidecars
(60 under docs and 10 under content/open-car) and 246 cache files. A headless
editor import exited 0 and regenerated all 70 sidecars and 246 cache files.
The final PCK contains no docs PNGs or docs PNG sidecars. Evidence:
`docs/evidence/phase14-reimport-all-assets.txt` and
`docs/evidence/phase14-generated-ignore.txt`. The test runner invokes a
headless editor import before GUT, and CI runs that test runner before export;
the generated inputs are recreated before packaging, so they need not be
committed.

## Windows executable export

The same release command used by CI was attempted locally. It exited 1 because
these templates are absent:

- `.../export_templates/4.7.2.stable/windows_debug_x86_64.exe`
- `.../export_templates/4.7.2.stable/windows_release_x86_64.exe`

No executable was produced and therefore no EXE size can be reported. The
release attempt's exact command and output are in
`docs/evidence/phase14-windows-export-final.txt`.
