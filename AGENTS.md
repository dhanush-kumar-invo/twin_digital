# Project rules

These rules apply to all work in this repository.

## Scope and source of truth

- The application is an offline vehicle component training viewer built with Godot 4 and GDScript, with a Windows export target.
- Keep the viewer engine generic and load vehicle-specific content from swappable content packages.
- The demo package is an open-licensed car. The customer-supplied T-90 package will be integrated later when its authorized assets and data are provided.
- Never invent vehicle specifications, component identities, procedures, descriptions, or other factual content. Use only approved source material and preserve its provenance.
- Treat `context.md` as the source for PDS 36 wording and deliverables. Do not infer or paraphrase PDS deliverables when the source is unavailable.

## Privacy and operation

- The application must work offline. Do not add network calls, remote services, online dependencies at runtime, or update checks.
- Do not collect, transmit, or store telemetry or analytics.

## Licensing

- Every dependency, tool-derived asset, and shipped content asset must have a permissive license compatible with the project’s intended distribution.
- Record license and source attribution for each dependency and content package. Do not include assets with unclear rights.

## Engineering and verification

- Every feature must have a documented, observable test before it is considered complete.
- Keep changes small, focused, and reviewable; commit small changes with clear messages.
- Preserve the separation between generic viewer behavior and vehicle-specific package data.
- Documentation-only tasks must not introduce application code.
