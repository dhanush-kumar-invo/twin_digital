# Windows application smoke test — verification tool

The application accepts a user argument after Godot's `--` separator:

```powershell
VehicleTrainingViewer.exe --headless -- --smoke-test "C:\path\to\content\open-car"
```

The package-folder argument must be an absolute path. `--headless` is an engine option before `--`; `--smoke-test` and its path are application user arguments after `--`. Godot 4.7.2's `--help` documents `--` as the user-argument separator and `--headless` as a supported engine option. See `docs/evidence/phase15-godot-argument-help.txt`.

On startup, smoke mode uses the same `ContentPackageLoader` as the viewer. It prints `SMOKE_TEST_PASS` with the manifest package name, number of component records, and model triangle count, then exits 0. A package load failure prints the loader error and exits 1. Invalid/missing arguments print a usage error and exit 2. Unit coverage is in `tests/unit/test_package_smoke_test.gd`.

Local verification ran against the editor project executable and `content/open-car`; it did not exercise an exported EXE. A local Windows release export attempt exited 1 because the Godot 4.7.2 Windows debug and release templates are absent. Therefore whether the release EXE accepts `--headless` is **BLOCKED locally / UNVERIFIED overall**. Evidence: `docs/evidence/phase15-windows-export-attempt.txt`.

The Windows workflow runs the release EXE against the adjacent `content/open-car` path. Exported-EXE acceptance remains **UNVERIFIED** until that CI step and artifact are observed.
