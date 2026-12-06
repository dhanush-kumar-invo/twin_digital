# Network audit

Review date: 2026-12-07. Scope: application GDScript inventory listed below, plus a short runtime observation of the launched Godot project process. This is bounded evidence; it does not prove that no other program or driver on the machine used the network.

## Static scan

The application-script inventory is saved verbatim in `docs/evidence/phase6-runtime-script-inventory.txt`. It includes `core/`, `viewer/`, and `ui/` runtime scripts and excludes tests, developer tools, vendored GUT, and generated `.godot` files. The exact search terms and result are in `docs/evidence/phase6-static-network-scan.txt`.

Search pattern: HTTP/HTTPS request clients, WebSocket/TCP/UDP packet APIs, TLS/SSL, URLs, host connection methods, socket and send operations. Result: **no matches** in the listed application scripts. This is a source scan, not a proof about Godot internals, the operating system, or future changes.

GUT contains a development-only update detector with HTTP-related source (`vendor/Gut/addons/gut/update_detector.gd`). It is not in the application-script inventory, and the application does not call it. Keep GUT confined to development/test use.

## Runtime observation

Godot 4.7.2 was launched against this project with `--path C:\dev\vehicle-twin --quit-after 600`. `APPDATA` and `LOCALAPPDATA` were pointed at `.godot/test-data` inside the repository. At one sample about 800 ms after launch, `Get-NetTCPConnection -OwningProcess 22220` and `Get-NetUDPEndpoint -OwningProcess 22220` returned no endpoints; the launched process exited. Captured startup stdout/stderr contained only the Godot banner and project URL. Exact command, sample, process result and captured output: `docs/evidence/phase6-runtime-network-check.txt`, `docs/evidence/phase6-runtime.stdout.txt`, and `docs/evidence/phase6-runtime.stderr.txt`.

This single process snapshot found **no TCP connection or UDP endpoint at the sampled time**. It cannot rule out a brief connection before/after the sample, nor activity by other processes.

## Certificate-store message

The warning text and the run that emitted it are not present in the retained evidence. Searches of saved logs and evidence did not locate a certificate-store message. Its source and cause are therefore **UNKNOWN**. A warning about a certificate store, by itself, is not evidence that a network request occurred; it may concern availability of trust roots. Because the original message/run is unavailable, this project cannot establish what it meant or whether a request accompanied it. The runtime snapshot above is limited to the process and sample time stated.
