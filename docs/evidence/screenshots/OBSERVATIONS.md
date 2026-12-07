# Screenshot observations

These are visual notes from opening each PNG in the local image viewer. “No obvious z-fighting” is limited to the still image; flicker cannot be judged from a still.

| Screenshot | What is visible |
|---|---|
| `01-main-menu.png` | A centered `Open Viewer` button appears on a plain gray background; the version label is at the lower right. |
| `02-open-car-default.png` | The open-car package name and a red convertible model are visible, with the `CONTENT STATUS: DEMO` banner. The component tree shows its root row and says `No package loaded`. |
| `03-component-selected.png` | The selected node label reads `rigthdoor_Material #71_0`; the vehicle remains centered. The component ID is wrapped one character per line, the selected tree row is not visible in the collapsed tree, and the panel visibly says `No component data available`. |
| `04-hide-exterior.png` | The cabin and a front compartment area are exposed after hiding selected exterior-named nodes; several red and light-colored exterior pieces remain visible. |
| `06-exploded.png` | The red convertible is spread apart at the midpoint explode setting; some geometry extends beyond the lower edge of the viewport. |
| `07-lesson-library.png` | Lesson titles appear over the right-side tree area; long titles extend past the right edge. The open-car remains visible behind the panel. |
| `08-lesson-step.png` | `Step 1 of 2` and `Locate: Sketchfab_model` are visible. The selected model is orange-highlighted and the component ID wraps vertically in the information panel. |
| `09-about-screen.png` | The About panel shows version `0.1.0`, the CC BY 4.0 licence name, demo status, and attribution text. The translucent panel overlays the model. The capture harness had to reveal it because the About button handler left the panel hidden. |
| `10-test-assembly.png` | The package name `Original Primitive Test Assembly` and its white primitive shapes are visible; the status banner says demo. The component tree says `No package loaded`. |
| `11-demo-car.png` | The package name `Generic Demo Car` and blue/cyan/gray primitive geometry are visible; the status banner says demo. The component tree says `No package loaded`. |

`05-engine-bay-focus.png` was not generated: the package’s `Engine Bay` group has an empty ID list. The skip is recorded in `MANIFEST.md` and the capture log.
