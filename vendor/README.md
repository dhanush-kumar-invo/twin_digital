# Vendored development dependencies

GUT is pinned as the `vendor/Gut` Git submodule. Its MIT license is at `vendor/Gut/addons/gut/LICENSE.md`. The test runner copies only the Godot addon from that source into `addons/gut`; the application does not contact GUT or any network service at runtime. CI initializes submodules for the test job.
