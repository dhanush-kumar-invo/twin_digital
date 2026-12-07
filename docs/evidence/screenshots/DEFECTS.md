# Screenshot defects

Severity meanings: **blocks demo** prevents the requested visible workflow from being demonstrated as represented; **annoying** impairs inspection or navigation; **cosmetic** does not prevent the state from being understood.

## Blocks demo

- **About panel does not open from its button.** `09-about-screen.png` shows the About panel only after the capture harness made it visible; the button handler populated its text but left it hidden. The normal button path therefore does not present the attribution panel.
- **Selected component details are unreadable and tree selection is not visible.** `03-component-selected.png` and `08-lesson-step.png` show the component ID wrapping one character per line and extending below the panel. The tree remains collapsed at `Sketchfab_model`; the selected door row is not visible. The info panel reads `No component data available` in the still although the capture log reports its internal state `No approved data`.

## Annoying

- **Lesson panel overlaps the component tree.** `07-lesson-library.png` and `08-lesson-step.png` show lesson text over the tree area; long lesson titles are cut off at the right edge.
- **Tree status is stale after package load.** `02-open-car-default.png`, `10-test-assembly.png`, and `11-demo-car.png` show a loaded model and banner, while the tree panel says `No package loaded`.
- **Exploded model is clipped by the viewport.** `06-exploded.png` shows exploded pieces extending beyond the lower edge of the frame.
- **Hide-exterior state leaves exterior pieces visible.** `04-hide-exterior.png` exposes the cabin and engine area, but red and light-colored exterior pieces remain around the front and rear; this is a partial exposure state.
- **About text overlays the model.** `09-about-screen.png` shows the translucent About panel over the model, with attribution text crossing the model silhouette.

## Cosmetic

- **Main menu is sparse.** `01-main-menu.png` shows the centered `Open Viewer` button and version label against a plain background.
- **Selected mesh highlight is not distinct in the still.** `03-component-selected.png` shows the selected door mesh, but the color change is difficult to distinguish at this zoom.

No black or empty viewport was captured. Static screenshots cannot establish flicker; no obvious z-fighting was visible in the inspected stills. These are still-image observations, not a temporal test.
