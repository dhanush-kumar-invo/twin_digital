# Portable Windows release steps — DRAFT

**Status:** Windows export is **BLOCKED** on this machine because matching Godot 4.7.2 export templates are not installed. Installer creation is **BLOCKED** because no installer compiler was found. These are manual steps for a later release operator; they have not been executed or verified.

## Prepare the build machine

1. Install/use Godot 4.7.2 stable matching the project version.
2. In Godot, open **Editor > Manage Export Templates** and install the matching 4.7.2 stable templates. Do not substitute templates from another engine version.
3. Confirm the expected Windows templates exist under `%APPDATA%\Godot\export_templates\4.7.2.stable\` (`windows_debug_x86_64.exe` and `windows_release_x86_64.exe`).
4. From the repository root, ensure `build\windows` exists and run:

   ```powershell
   New-Item -ItemType Directory -Force build\windows
   godot --headless --path . --export-release "Windows Desktop" build/windows/VehicleTrainingViewer.exe
   ```

5. Record the actual exit code and output. Run the produced application on the target Windows version and verify package selection with network disconnected before calling the export usable.

## Assemble a portable ZIP

After a successful export and review:

1. Create a clean staging directory outside the repository build tree.
2. Copy `VehicleTrainingViewer.exe` and any `.pck` file actually emitted by the exporter into it. Do not assume whether the PCK is embedded; inspect the export output.
3. Include a release README, `CHANGELOG.md`, and only content packages with reviewed rights/provenance. Preserve package attribution and licence files beside each package.
4. Test the staged copy from a clean Windows machine with network disconnected, using only files in the staging directory.
5. Zip the staging directory and label the archive with version `0.1.0`; record a checksum and test result in release records.

No installer script is provided because the local check found no installed Inno Setup, NSIS, WiX, or Advanced Installer compiler. Do not distribute this draft as an approved release procedure until an export and clean-machine test pass.
