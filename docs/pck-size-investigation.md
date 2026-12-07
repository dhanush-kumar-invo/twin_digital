# PCK size comparison

## Observed exports

The retained export logs report 21,599,988 bytes for the earlier PCK and 16,690,740 bytes for the later PCK. Both logs list 74 resource paths, and the saved comparison reports zero differing paths. The earlier PCK binary is no longer present, so its resource-level packed sizes cannot be recovered from the retained files.

There is also a historical note in `docs/overnight-log.md` reporting a different earlier trial size (21,599,972 bytes). That conflicts with the raw export evidence and the dedicated comparison output, which say 21,599,988 bytes. The discrepancy is recorded, not reconciled.

The export preset at the earlier recorded commit (`623a02f`) matches the current preset: `all_resources`, the same exclusion list, `encrypt_pck=false`, `encrypt_directory=false`, BPTC/S3TC enabled, ETC/ETC2 disabled, and x86_64. The current output in `build/` contains one PCK, 16,690,740 bytes. The logs do not record per-resource byte sizes.

The saved import-cache measurements are from different cache snapshots and do not identify which packed resource bytes changed between these exports. They are insufficient to explain the PCK size difference. No claim is made that compression, cache state, or any particular resource caused the change.

**Cause: UNKNOWN.** The evidence does not permit a data-based attribution. The exact prior resource byte sizes and prior import-cache snapshot associated with its export are unavailable.

Evidence: `docs/evidence/phase14-export-compare.txt`, `phase14-export-filter-test.txt`, `phase14-export-final.txt`, `phase14-reimport-all-assets.txt`, and the current/earlier preset comparison in `phase15-pck-settings.txt`.
