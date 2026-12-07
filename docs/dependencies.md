# Development dependencies

| Dependency | Version or pin | License | Use |
|---|---|---|---|
| Godot Engine | 4.7.2 in local verification and CI | MIT | Project editor, headless test runner, Windows export |
| GUT | 9.7.1, pinned submodule commit `aeb5d4f3f7f0a6c9b5e178876d6c99b791fda605` | MIT; see `vendor/Gut/addons/gut/LICENSE.md` | Development-only GDScript tests; excluded from Windows export |
| `actions/checkout` | v4 | MIT | GitHub Actions checkout, including GUT submodule |
| `chickensoft-games/setup-godot` | v2 | MIT | Installs Godot and export templates on the GitHub Actions runner |
| `actions/upload-artifact` | v4 | MIT | Uploads the Windows executable and PCK from a successful CI run |

GUT source is checked out only for development and CI. `scripts/prepare_gut.ps1` copies its addon into the ignored `addons/gut` working directory. The Windows application has no runtime dependency on GUT or an online service.
