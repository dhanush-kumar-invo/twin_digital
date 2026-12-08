# Presenter runbook — DRAFT

- VERIFIED release setup: extract the ZIP with EXE, PCK and content intact. Plug in laptop power, select a 1920×1080 presentation display where available, and confirm the intended GPU using the startup renderer line. Both adapters were measured on this laptop. [Performance](performance.md)
- VERIFIED preflight: run the extracted executable with `--headless -- --smoke-test "<absolute path to content/open-car>"`. Expect exit 0 and SMOKE_TEST_PASS. [Smoke evidence](evidence/demo-night/task-5-artifact.txt)
- VERIFIED GUI checkpoint: launch `run_demo.bat presenter`, then choose Experience. Compare against the [release frame](evidence/demo-night/release-experience.png) and [1366×768 rehearsal](evidence/demo-night/review-1366x768.png). The GUI check used the executable directly with the same Presenter argument.
- VERIFIED keys and demo order appear in [Presenter guide](presenter-guide.md) and [script](demo-script.md).

| Issue | Response |
|---|---|
| Black window | UNVERIFIED recovery: check the extraction for the matching EXE and PCK, relaunch windowed, and retain stderr if the problem persists. Use the stills if it persists. |
| Package error | VERIFIED diagnostic path: check that the package folder has the GLB and both JSON files and run the smoke test against its absolute path. |
| Slow frame | UNVERIFIED recovery: compare the active adapter, VSync mode and screen size with the measured runs. Use the 1366×768 rehearsal stills if live performance is unsuitable. |

BLOCKED: full recorded fallback of the five-minute script. The release PNG writer produced 1152×648 after a 1920×1080 request. A 1920×1080 sequence and a suitable encoder were not established. [Movie output](evidence/demo-night/task-5-gui.txt) · [Encoder check](evidence/video-course-inventory.txt)
