# Miata video course plan

| Scene | Method | Status | Input needed | Narration |
|---|---|---|---|---|
| S1 Exterior orbit | Generated concept | EXISTS | — | No approved text |
| S2 Bonnet reveal and slow camera rise | Generated concept | EXISTS | — | No approved text |
| S3 Engine bay push-in | Generated concept | EXISTS | — | No approved text |
| S4 Whole assembly lift with car in view | Generated concept | EXISTS | Confirm only if a replacement is wanted | No approved text |
| S4b Engine reveal | Generated concept and separate review labels | CONCEPT | Confirm exact part targets on verified geometry | No approved text |
| S5 Why oil matters | Generic AI cutaway and local narrated schematic | DRAFT | Verify sources and approve narration before screening | Four draft rows |
| S6 Consequences of skipping service | Generic diagram | BLOCKED | Approved text and source | No approved text |
| S7 Preparation | App checklist | BLOCKED | Approved items and sources | No approved text |
| S8 Service steps | App recording, one clip per approved step | BLOCKED | Approved procedure and confirmed nodes | No approved text |
| S9 Hand over | App title card then hands-on viewer | EXISTS | Optional approved recap line | Placeholder only |

Six generated clips are recorded against the cap of ten. API cost was not reported. See the [reconciled clip inventory](video-course-manifest.md) and [request audit](video-request-audit.md).

## Node audit

The [32 raw matches](evidence/video-course-nodes.txt) include the full ID, path, own-mesh flag and triangle count. Matching substrings are search candidates only. Names do not establish identity. No hits for sump, drain, dipstick, filler, filter or gasket. S4b has candidates but lacks approved IDs. S8 cannot be mapped to a complete step list without approved steps and the corresponding meshes.

Exclude from stock naturally aspirated reference labels: turbocharger, charge-air intercooler, intercooler fan. These are exclusion names, with no mapping to model nodes. Mazda describes its later turbocharged variant and its intercooler in its [2004 Mazdaspeed specification](https://news.mazdausa.com/download/04-MS-MX-5-Miata-Spec-Sheet.pdf).

## Recording and narration

The four S5 entries in course_script.csv are DRAFT. A blank source or approver fails the recorder validation. The S5 narrated WebM is DRAFT and must not be shown until the owner fills the source and approver, including source page and approval date. Voice method: Windows System.Speech.Synthesis.SpeechSynthesizer with an installed en-US voice selected by hints. The exact voice name and redistribution terms are UNKNOWN. Each row needs narration, source URL, source page, approver and a real ISO date. The recorder imports the CSV without changing it, verifies that a selected highlight ID maps to a mesh with approval metadata, and uses only the approved row for the caption and SRT. No SRT is emitted for the fallback. The scene JSON contains a duration, scene and line number, camera offsets relative to the chosen target, and zero or one highlighted component ID. For S9, the caption covers the recap half only. The hands-on view keeps the same model instance.

The exact S9 recorder command is in [recording evidence](evidence/video-course-recording.txt). A 1920x1080 viewport produced a 1152x648 OGV at 24 fps on this setup. The caption font is 32 viewport pixels. Output at 1920x1080 is unverified. FFmpeg is unavailable on PATH.

## Optional S4 replacement

[Exact prompt](../tools/course/s4-replacement-prompt.txt). Reference: scene-04-start.png, the listed near-final frame of S3. Requested duration 8 seconds at 1920x1080, Kling 4.0 image-to-video. Expected cost UNKNOWN from the API reference and retained records. Replacement requires a separate approval and counts as one more clip.

The S9 sample frames show a centered Start hands on card with the fallback and then the Experience UI. The same red Miata stays in frame, and the picker stays hidden. The fallback is readable in the recorded 1152x648 sample.

## Course scope decision

The owner selected the full service procedure. Procedure sources and approved component mappings remain pending.
