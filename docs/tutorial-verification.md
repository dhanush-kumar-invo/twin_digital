# Tutorial verification

## Oil change feasibility

VERIFIED: The three-package name search returned 20 matches for open-car and none for demo-car or test-assembly. The complete output includes component IDs, node paths, mesh flags and own triangle counts. The open-car mesh named oilcap__0 has 168 triangles and is a candidate for visual review. No part identity or use is established by this audit. See [raw evidence](evidence/tutorial-oil-node-audit.txt).

## Video

CONFIRMED: Godot 4.7 states “The only supported format in core is Ogg Theora” in [Playing videos](https://docs.godotengine.org/en/4.7/tutorials/animation/playing_videos.html). The [VideoStream file property](https://docs.godotengine.org/en/4.7/classes/class_videostream.html) accepts a .ogv path for Theora. Keep the original .ogv beside the package metadata under the adjacent content folder copied into the portable release. For embedded media, use the resource selection modes in [Exporting projects](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_projects.html). End-to-end module video playback in a release export is UNVERIFIED.

CONFIRMED: Godot documents the command “godot --path /path/to/your_project --write-movie output.avi” in [Creating movies](https://docs.godotengine.org/en/4.7/tutorials/animation/creating_movies.html). Its 4.7 documentation also describes editor-build OGV recording. The local executable help and real recording are in [CLI evidence](evidence/tutorial-engine-help.txt) and [recording evidence](evidence/tutorial-movie.txt).

VERIFIED: The local .ogv decoded in Godot. Three sampled frames showed the highlighted vehicle, lesson panel and unapproved-text fallback. The clip uses an existing node-location module. No maintenance narration was supplied. FFmpeg was unavailable on PATH. See [environment evidence](evidence/tutorial-environment.txt).

## Screenshot observations

Both resolutions showed both opening buttons, the module list, a step with the approved-text fallback, Start hands on, and the full vehicle with the component tree after handover. The first capture attempt displayed the opening menu over the viewer because the harness did not register the menu as the active scene. The corrected captures remove that overlap. The last sample lesson zooms tightly into the selected geometry, which fills the viewport in the handover frame. The Experience frame restores the full vehicle. Review covered all ten PNGs and three sampled video frames. Playback in the deployed module UI remains UNVERIFIED.

## Authoring

Fill the package CSV with approved text and source metadata. Import with:

    python tools/import_tutorial_script.py content/open-car content/open-car/tutorial_script.csv

The current player focuses one component per step. Import rejects multiple IDs per row and refuses to overwrite approved narration. The CSV title column is prefilled from existing lesson names for reference.
