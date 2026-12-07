# Defect review

Severity: **blocks demo** prevents use or clear interpretation of a required state; **annoying** impairs but does not prevent use; **cosmetic** is presentational. Fixed claims cite after screenshots and real-input run logs. Open items remain unresolved.

## Fixed

- **About button did not open/close its panel — fixed.** Real About button clicks opened and closed the panel; opening hides the model and closing restores it. Evidence: `09-about-screen-after.png` at both sizes; `phase13-ui-1920-final4.txt`, `phase13-ui-1366-final2.txt`.
- **Selected component information was unreadable or inconsistent, and selected tree row was not visible — fixed.** IDs and paths remain one-line ellipses; selected row is visible/scrolled; pending text says exactly “No approved data”. Evidence: `03-component-selected-after.png` at both sizes and corresponding UI-run logs.
- **Tree displayed stale “No package loaded” after loading — fixed.** Loaded package tree/status is present in open-car, test-assembly and demo-car captures. Evidence: `02-package-loaded-after.png`, `10-test-assembly-after.png`, `11-demo-car-after.png` at both sizes.
- **Lesson panel overlapped tree and long title handling was defective — fixed for tested layouts.** Tree and lesson panel are disjoint at both target sizes. Evidence: `07-lesson-library-after.png`, `08-lesson-step-after.png`, run assertion `lesson-tree-not-overlapped`.
- **Exploded view clipped and reset did not prove exact restoration — fixed in tested state.** Midpoint geometry fits the viewport and a real Reset all click restored original transforms. Evidence: `06-exploded-after.png` and UI-run logs.
- **About attribution text overlapped the model — fixed by hiding the model while About is open.** Evidence: `09-about-screen-after.png` and About open/close assertions in UI-run logs.
- **Selected highlight was difficult to distinguish — fixed in inspected stills.** Cyan highlight is visible at the tested default camera. Evidence: `03-component-selected-after.png`, `08-lesson-step-after.png` at both sizes.

## Open / partial

- **Hide selected assemblies does not expose a semantically determined interior — partial, annoying.** The accurately labelled control and package structure selected hide IDs; capture logs enumerate meshes still visible because their parent chain does not include the chosen hidden ID. These records do not establish semantic interior/exterior classification. The model was not edited and the control behavior did not change. Evidence: `04-hide-exterior-after.png` at both resolutions and `phase14-hide-label-1920.txt` / `phase14-hide-label-1366.txt`.
- **Main menu remains visually sparse — cosmetic, open.** The screenshots show a centered Open Viewer button and version label on a plain gray background. This was not in the listed fixes. Evidence: `01-main-menu.png` at both sizes.
- **Attribution displays raw Markdown markers — cosmetic, open.** Text is readable and the model is hidden behind About, but formatting markers from `ATTRIBUTION.md` appear literally. Evidence: `09-about-screen-after.png` at both sizes.
- **Dotted seams appear on some car surfaces; source is unknown.** Still screenshots cannot determine whether these are texture/mesh edges, z-fighting, or another cause, and cannot assess flicker. No fix attempted. Severity undetermined. Evidence: car captures, especially `02-package-loaded-after.png`; temporal behavior remains unverified.
