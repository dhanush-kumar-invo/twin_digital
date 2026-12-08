# Claims changes

Every changed sentence appears below in its original and revised line.

```diff
diff --git a/docs/capability-brief.md b/docs/capability-brief.md
index 24b9dde..800e3b2 100644
--- a/docs/capability-brief.md
+++ b/docs/capability-brief.md
@@ -3,2 +3,2 @@
-- VERIFIED **Viewer.** The Windows release opens a loaded civilian Miata in Experience and shows the component tree, package status and Presenter controls. The demo uses open, unclassified civilian data as a stand-in. No component text is customer approved. [Release capture](evidence/demo-night/task-5-gui.txt) · [Package audit](evidence/phase2-open-car-audit.txt)
-- VERIFIED **Offline design evidence.** Earlier source inspection and a bounded runtime endpoint check are recorded. Disconnected clean-machine operation is UNVERIFIED. [Source scan](evidence/phase6-static-network-scan.txt) · [Runtime endpoint check](evidence/phase6-runtime-network-check.txt)
+- VERIFIED **Viewer.** The Windows release opens a loaded civilian Miata in Experience and shows the component tree, package status and Presenter controls. [Release capture](evidence/demo-night/task-5-gui.txt) The open-car audit reports 527 missing approver fields. [Open-car audit](evidence/demo-night/task-8-audit-open-car.txt)
+- VERIFIED **Offline design evidence.** The source scan and endpoint sample cover the inspected files and sampled process. [Source scan](evidence/phase6-static-network-scan.txt) · [Endpoint sample](evidence/phase6-runtime-network-check.txt) Disconnected deployment on customer hardware is UNVERIFIED.
@@ -7,2 +7,2 @@
-- VERIFIED **Demo attribution.** The About panel displays the Miata’s CC BY 4.0 credit. The repository records dependency licensing and open provenance items. [Rehearsal observations](evidence/demo-night/OBSERVATIONS.md) · [Licence inventory](licences.md)
-- BLOCKED **Later phases.** The customer package, content approval workflow acceptance, AR and VR remain future work. The project still needs authorised customer assets, named approvers and target hardware. [Requirements and evidence](traceability.md)
+- VERIFIED **Demo attribution.** The About panel displays the Miata’s CC BY 4.0 credit. [Rehearsal](evidence/demo-night/OBSERVATIONS.md) The repository records dependency licensing and open provenance items. [Licence inventory](licences.md)
+- BLOCKED **Later phases.** AR and VR delivery is UNVERIFIED. Customer assets, approval and hardware acceptance remain open. [Requirements and evidence](traceability.md)
diff --git a/docs/demo-script.md b/docs/demo-script.md
index 4a31bb5..35aee70 100644
--- a/docs/demo-script.md
+++ b/docs/demo-script.md
@@ -3 +3 @@
-VERIFIED actions below were rehearsed with input at both resolutions. [Rehearsal](evidence/demo-night/OBSERVATIONS.md)
+The links identify the recorded checks for each presenter moment.
@@ -7,9 +7,9 @@ VERIFIED actions below were rehearsed with input at both resolutions. [Rehearsal
-| 0:00–0:25 | “This is the civilian demo package. I’ll open the hands-on viewer.” | Launch in Presenter mode, choose Experience. |
-| 0:25–0:55 | “I can inspect the model from another angle.” | Left-drag and scroll. Press R to reframe. |
-| 0:55–1:30 | “Either the tree or the model can select a component. Its metadata is still pending.” | F7, click a tree row. F7, click a visible mesh. |
-| 1:30–2:15 | “Visibility controls operate on the assemblies I select.” | F7, select a listed assembly and toggle Hide selected assemblies. Restore it. F7, select a row, click Isolate then Restore. |
-| 2:15–2:45 | “The slider separates assemblies so we can inspect the geometry.” | F7, move Explode assembly view to the midpoint. Click Reset all. |
-| 2:45–3:25 | “A sample lesson links its step to model geometry.” | F7, open Lessons, select a sample lesson, advance a step, then Close. |
-| 3:25–4:00 | “A second package can load in the same running viewer.” | F7, F10, choose test-assembly, then Select Current Folder. |
-| 4:00–4:35 | “About shows the loaded package licence and attribution.” | F7 to credits. Use F10 to reload open-car and click About. |
-| 4:35–5:00 | “That completes the viewer rehearsal.” | F7, F6 to return to the opening screen. |
+| 0:00–0:25 | “This is the civilian demo package. [Release capture](evidence/demo-night/task-5-gui.txt) I’ll open the hands-on viewer.” | Launch in Presenter mode, choose Experience. |
+| 0:25–0:55 | “I can inspect the model from another angle.” [Input run](evidence/demo-night/review-tests.txt) | Left-drag and scroll. Press R to reframe. |
+| 0:55–1:30 | “Either the tree or the model can select a component. [Input run](evidence/demo-night/review-tests.txt) Its metadata is still pending.” [Rehearsal](evidence/demo-night/OBSERVATIONS.md) | F7, click a tree row. F7, click a visible mesh. |
+| 1:30–2:15 | “Visibility controls operate on the assemblies I select.” [Input run](evidence/demo-night/review-tests.txt) | F7, select a listed assembly and toggle Hide selected assemblies. Restore it. F7, select a row, click Isolate then Restore. |
+| 2:15–2:45 | “The slider separates assemblies so we can inspect the geometry.” [Input run](evidence/demo-night/review-tests.txt) | F7, move Explode assembly view to the midpoint. Click Reset all. |
+| 2:45–3:25 | “A sample lesson links its step to model geometry.” [Rehearsal](evidence/demo-night/OBSERVATIONS.md) | F7, open Lessons, select a sample lesson, then Close. Advancing to the next step during this rehearsal is UNVERIFIED. |
+| 3:25–4:00 | “A second package can load in the same running viewer.” [Input run](evidence/demo-night/review-tests.txt) | F7, F10, choose test-assembly, then Select Current Folder. |
+| 4:00–4:35 | “About shows the loaded package licence and attribution.” [Rehearsal](evidence/demo-night/OBSERVATIONS.md) | F7 to credits. Use F10 to reload open-car and click About. |
+| 4:35–5:00 | “That completes the viewer rehearsal.” [Input run](evidence/demo-night/review-tests.txt) | F7, F6 to return to the opening screen. |
diff --git a/docs/qa-prep.md b/docs/qa-prep.md
index c813a01..defbfa3 100644
--- a/docs/qa-prep.md
+++ b/docs/qa-prep.md
@@ -4,3 +4,3 @@
-2. **Can it work disconnected?** UNVERIFIED on a clean disconnected target. The earlier scan and bounded endpoint observation are recorded. [Network audit](network-audit.md)
-3. **Are the demo assets licensed?** VERIFIED for the recorded licence and displayed attribution. Open provenance items remain unresolved. [Licences](licences.md)
-4. **Who approves descriptions?** BLOCKED pending customer approver nomination and signed-off data. The demo visibly marks pending data. [Rehearsal](evidence/demo-night/OBSERVATIONS.md)
+2. **Can it work disconnected?** Disconnected deployment on customer hardware is UNVERIFIED. The recorded scan and endpoint observation cover the inspected files and sampled process. [Source scan](evidence/phase6-static-network-scan.txt) · [Endpoint sample](evidence/phase6-runtime-network-check.txt)
+3. **Are the demo assets licensed?** Miata attribution was displayed during rehearsal. [Rehearsal](evidence/demo-night/OBSERVATIONS.md) The licence inventory records open provenance items. [Licences](licences.md)
+4. **Who approves descriptions?** BLOCKED pending customer approver nomination and signed-off data. [Traceability](traceability.md) The demo visibly marks pending data. [Rehearsal](evidence/demo-night/OBSERVATIONS.md)
@@ -8 +8 @@
-6. **What hardware is needed?** UNVERIFIED on customer hardware. The development laptop and measured GPU modes are documented. [Performance](performance.md)
+6. **What hardware is needed?** Customer hardware acceptance is UNVERIFIED. The development laptop and measured GPU modes are documented. [Performance](performance.md)
@@ -10,2 +10,2 @@
-8. **Is an offline installer ready?** BLOCKED. The ZIP is verified and clean-machine installer acceptance is pending. [Traceability](traceability.md)
-9. **Does VR work?** UNVERIFIED. The repo contains a research plan. [VR spike plan](vr-spike-plan.md)
+8. **Is an offline installer ready?** The portable ZIP was exercised in the recorded run. [Artifact evidence](evidence/demo-night/task-5-artifact.txt) Clean-machine installer acceptance is UNVERIFIED.
+9. **Does VR work?** VR operation is UNVERIFIED. The repo contains a research plan. [VR spike plan](vr-spike-plan.md)
```
