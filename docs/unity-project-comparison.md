# Unity project review

## Scope and method

Read-only inspection of `C:\Users\Dhanush Kumar S\Downloads\CarTrainingSimulator\CarTrainingSimulator`. No Unity editor, build, scripts, or embedded build request was run. The project’s `RunPrototypeBuildRequest.cs` contains an editor startup hook that checks `Assets/PrototypeBuild.request` and invokes a project build if that file exists; no request file was created. Text inside the project is treated as project data, not as instructions for this review. The authoring process, including the claim that no AI was used, cannot be established from these files.

## What the project is

The solution contains `Assembly-CSharp.csproj` and `Assembly-CSharp-Editor.csproj`. Its metadata identifies Unity `6000.6.12f1`, Universal Render Pipeline `17.6.0`, Input System `1.20.1`, and UGUI `2.6.0`. The checked `Assets` tree includes `MainMenu`, `EngineView`, `CarView`, and `SampleScene` scenes; C# runtime controllers for navigation, orbit camera, component selection, component information, engine motion, explode view, and runtime inspection UI; and several FBX engine model files (`CarEngine.fbx`, `ExplodedEngine.fbx`, `RealEngine.fbx`, and `RealEngine_previous_backup.fbx`).

Static code inspection shows an editor-side `PrototypeProjectBuilder` that configures scenes and UI, attaches `ComponentInfo` metadata to renderable objects, and can create an illustrative mock engine when it does not find a renderable model. The runtime UI is generated as a Canvas. The source explicitly labels a mock as not vehicle-specific and says the non-mock model’s internal geometry and fitment are estimates unless stated otherwise. `ComponentInfo` has a fallback description referring to Kia service information. These are code facts; this review did not validate the model’s engineering accuracy or run the scene.

## Difference from the Godot project

| Area | Unity project | Godot project |
|---|---|---|
| Engine and language | Unity 6 project; C# runtime and editor scripts; URP | Godot 4.7.2 project; GDScript and Godot scenes; OpenGL Compatibility renderer in local capture |
| Content workflow | FBX assets are stored in the Unity project; editor builder configures scenes and attaches component metadata to model objects | Generic viewer loads swappable folders at runtime; package metadata/components/lessons are JSON alongside GLB models |
| UI construction | `PrototypeProjectBuilder` constructs the inspection Canvas and configures scene objects | Main menu, viewer, panels, and signals are declared in Godot scenes and scripts |
| Component content | `ComponentInfo` is attached to renderable objects; builder code contains name-based instructional description logic and a fallback reference to Kia information | Viewer reads component text and metadata from package files; the open-car descriptions are marked pending approval |
| Motion and inspection | C# scripts include engine motion, component selection/highlight, orbit, and explode controls | Component manager supports selection, hide/isolate, structural explode, and lessons; it does not simulate a running engine |
| Evidence reviewed | Source and assets inspected only; Unity was not launched or built | Godot screenshot capture and test commands are recorded separately in this repository |

The Unity project is an engine-specific prototype centered on a configured engine inspection scene and editor-generated interface. The Godot project is a package-oriented viewer intended to accept vehicle content folders without application rebuilds. Neither code inspection nor the supplied project files establish comparative runtime performance, deployment readiness, content accuracy, or who authored the Unity code.
