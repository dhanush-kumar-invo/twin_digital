# Technical guide — DRAFT

This draft records the implementation and commands verified locally. It is not a deployment or support manual.

## Project and package structure

The project uses Godot 4.7.2 and GDScript. Runtime responsibilities are separated across `core/` (package and lesson validation/loading), `viewer/` (camera and component state), `ui/` (screens and controls), `content/` (swappable package data), and `tests/`. See `docs/architecture.md` and `docs/asset-spec.md`.

A content package is a folder containing `model.glb`, `components.json`, and `package.json`; optional `lessons.json` and local images are supported. Component paths and names come from the model/package data. Descriptions require authorized approval. The package auditor checks mapping completeness and reports structural issues. Run, from the repository root:

```powershell
godot --headless --path . --script res://tools/audit_package.gd -- content/demo-car
```

## Tests and import

The repository test runner prepares the pinned GUT submodule, imports resources headlessly, runs the GUT suite, and runs Start-transition and transform-restoration integration checks:

```powershell
./scripts/run_tests.ps1
```

The locally used engine version and complete test evidence are recorded in `docs/evidence/phase5-runner.txt` and `docs/evidence/phase5-tests.txt`. The test command depends on a local Godot executable; GUT is development-only.

## Build and deployment status

`.github/workflows/ci.yml` configures recursive submodule checkout, Godot 4.7.2 setup, test execution, package audits and a Windows Desktop release export. A GitHub workflow run and Windows export have **not** been observed in this review; CI status is **UNVERIFIED**. The workflow configuration is not proof that an installer exists. No clean-machine install verification is recorded.

The application supports a verification-only smoke mode. See `docs/windows-smoke-test.md` for exact arguments and exit behavior. The source-project headless test passed locally; the exported executable remains **UNVERIFIED** until CI output and the portable archive are reviewed.

## Offline and network boundary

The application source static scan found no network-related call tokens in the inventoried runtime scripts, and one local Godot process snapshot observed no TCP/UDP endpoint. These bounded checks do not establish machine-wide inactivity; see `docs/network-audit.md`. GUT's update-detector code is development-only. The certificate-store warning's exact text/cause is unavailable and marked **UNKNOWN**.

## Licensing and provenance

Consult `docs/licences.md` for repository evidence and unknowns. Do not treat `UNKNOWN` entries as independently cleared for distribution. In particular, confirm content provenance and third-party action licences before a customer release.
