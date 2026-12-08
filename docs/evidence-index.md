# Evidence index — DRAFT

| Capability claim | Status | Evidence |
|---|---|---|
| Windows viewer | VERIFIED | [Release GUI](evidence/demo-night/task-5-gui.txt) |
| Offline design observations | VERIFIED local observations, disconnected installation UNVERIFIED | [Network audit](network-audit.md) |
| Package swap | VERIFIED | [Artifact smoke](evidence/demo-night/task-5-artifact.txt) |
| Audits and tests | VERIFIED | [Audits](evidence/phase8-tests-and-audits.txt), [local suite](evidence/demo-night/task-5-tests.txt) |
| Attribution | VERIFIED in rehearsal | [Observations](evidence/demo-night/OBSERVATIONS.md) |
| Customer package and future phases | BLOCKED | [Traceability](traceability.md) |

## Requirement index

| Requirement | Status | Evidence |
|---|---|---|
| REQ-001 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-002 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-003 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-004 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-005 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-006 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-007 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-008 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-009 | NOT STARTED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-010 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-011 | UNVERIFIED | `docs/evidence/phase6-static-network-scan.txt`; `docs/evidence/phase6-runtime-network-check.txt` |
| REQ-012 | PARTIAL | `docs/licences.md`; `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-013 | VERIFIED by inspection/test | `docs/evidence/phase8-generic-boundary-inspection.txt`; `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-014 | UNVERIFIED | `docs/performance.md`; `docs/evidence/phase1-nvidia-run.txt`; `docs/evidence/phase1-amd-run.txt` |
| REQ-015 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-016 | VERIFIED for stated hide/restore behavior | `docs/evidence/phase8-tests-and-audits.txt`; `docs/evidence/phase14-full-tests.txt`; `docs/evidence/phase14-hide-label-1920.txt`; `docs/evidence/phase14-hide-label-1366.txt` |
| REQ-017 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-018 | VERIFIED — mechanism; approval pending | `docs/evidence/phase8-tests-and-audits.txt`; `docs/evidence/phase2-open-car-audit.txt`; `docs/evidence/phase2-demo-car-audit.txt` |
| REQ-019 | PARTIAL | `docs/user-guide.md`; `docs/evidence/phase6-doc-review.txt` |
| REQ-020 | PARTIAL | `docs/instructor-guide.md`; `docs/evidence/phase6-doc-review.txt` |
| REQ-021 | PARTIAL | `docs/technical-guide.md`; `docs/evidence/phase6-doc-review.txt` |
| REQ-022 | BLOCKED (installer); EXE UNVERIFIED | `docs/evidence/phase12-actions-human-observation.txt`; `docs/evidence/phase12-workflow-inspection.txt`; `docs/evidence/phase15-windows-export-attempt.txt`; `docs/portable-release.md` |
| REQ-023 | NOT STARTED | `docs/evidence/phase7-tests.txt`; `CHANGELOG.md` |
| REQ-024 | NOT STARTED | `docs/portable-release.md` |
| REQ-025 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-026 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-027 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-028 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-029 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-030 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-031 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt`; `docs/evidence/phase3-transform-restore.txt` |
| REQ-032 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-033 | VERIFIED | `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-034 | VERIFIED locally; CI VERIFIED by human observation | `docs/evidence/phase12-full-tests.txt`; `docs/evidence/phase12-package-audits.txt`; `docs/evidence/phase12-actions-human-observation.txt`; `docs/evidence/phase8-tests-and-audits.txt` |
| REQ-035 | VERIFIED as a node-name keyword search aid; no component semantics assigned. | `docs/evidence/phase11-engine-candidate-report.txt`; `docs/evidence/phase11-csv-reader-check.txt` |
| REQ-036 | VERIFIED | `docs/evidence/phase9-final-tests.txt`; `docs/evidence/phase9-importer-cli.txt`; `docs/evidence/phase11-csv-rejection-messages.txt`; `docs/evidence/phase11-guide-commands.txt` |
| REQ-037 | VERIFIED for validator and demo package banner. | `docs/evidence/phase9-final-tests.txt`; `docs/evidence/phase9-final-package-audits.txt` |
| REQ-038 | VERIFIED for fixture-based populated and empty groups; open-car Engine Bay IDs remain empty for human curation. | `docs/evidence/phase9-final-tests.txt` |
| REQ-039 | VERIFIED using fixture records; open-car component descriptions remain pending. | `docs/evidence/phase9-final-tests.txt` |
| REQ-040 | VERIFIED using open-car attribution and package metadata. | `docs/evidence/phase9-final-tests.txt` |
| REQ-041 | VERIFIED for no count decrease against main; failure branch is code-inspected, not separately induced. | `docs/evidence/phase9-test-integrity.txt` |
| REQ-042 | VERIFIED | `docs/evidence/phase10-tests.txt`; `docs/evidence/phase10-clipboard-integration.txt` |
| REQ-043 | VERIFIED | `docs/evidence/phase10-tests.txt`; `docs/evidence/phase10-godot-cli-help.txt` |
| REQ-044 | VERIFIED | `docs/evidence/phase10-tests.txt`; `docs/evidence/phase10-applier-cli.txt` |
| REQ-045 | VERIFIED for portable ZIP and headless load | docs/evidence/handover-green.txt; docs/evidence/handover-artifact.txt |
| REQ-046 | VERIFIED for Tutorial entry and both visible choices | docs/evidence/tutorial-capture.txt |
| REQ-047 | VERIFIED for existing package order | docs/evidence/tutorial-capture.txt |
| REQ-048 | VERIFIED for navigation and fallback; approved narration rendering UNVERIFIED | docs/evidence/tutorial-capture.txt; docs/evidence/tutorial-importer-tests.txt |
| REQ-049 | VERIFIED | docs/evidence/tutorial-capture.txt |
| REQ-050 | UNVERIFIED for direct Experience entry and exported build | docs/evidence/tutorial-capture.txt |
| REQ-051 | UNVERIFIED for optional video in the deployed player; missing-video fallback observed | docs/tutorial-verification.md |
