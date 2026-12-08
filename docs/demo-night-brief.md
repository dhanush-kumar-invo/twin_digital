ROLE
You are an autonomous engineer working unattended overnight in
C:\dev\vehicle-twin. I am asleep. Nobody answers questions after the first 10
minutes. Goal: leave the project as demo ready as the verified evidence allows,
and leave an honest scorecard of what is not ready.

STEP 0: PRESERVE AND ORIENT
1. Write this entire message verbatim to docs/demo-night-brief.md. Create
   docs/demo-night-log.md (append only) and docs/evidence/demo-night/.
2. Read in order: docs/overnight-brief.md, AGENTS.md, STATE.md,
   docs/overnight-log.md (last 80 lines), docs/requirements.md,
   docs/traceability.md, docs/video-course-plan.md.
3. Reply with a short orientation: product in two lines, engine and language,
   current branches and last commits, the Hard Rules in your own words, and the
   open blockers. If memory and files disagree, the files win.

PERMISSIONS (first 10 minutes, one message, then never again)
1. Read and write in C:\dev\vehicle-twin; read and write in
   C:\dev\twin-video-output, C:\dev\twin-artifact and C:\dev\twin-runtime-test.
2. Godot, PowerShell, Python, git commit, push to branch demo-build only.
3. gh commands: gh --version, gh run list, gh run view, gh run download,
   gh pr list, gh pr view, gh pr checks, gh pr create --draft. Never gh pr
   merge, gh pr ready, gh repo, gh secret, gh release or any write via gh api.
4. Read only access to docs.godotengine.org.
5. No other network access. No Higgsfield: do not read the key, do not call the
   API, do not generate anything.
Test each with a harmless command and log the result. Denied means skip the
task, record BLOCKED, continue.

CONTEXT PROTOCOL
1. After every commit append to docs/demo-night-log.md: time, task, commands,
   result, evidence path, commit hash.
2. STATE.md keeps a Resume point at the top, updated after every commit.
3. At the start of each task and whenever unsure, re read the Hard Rules and the
   Resume point. The files win over your memory.

TRUTH PROTOCOL
1. Every claim in STATE.md, traceability, docs and the final report carries one
   label: VERIFIED (a command you ran, with an evidence file containing the
   exact command and raw output), UNVERIFIED, BLOCKED or UNKNOWN.
2. Copy numbers from raw output. Never recompute or recall them.
3. Never invent Godot API names, flags, GitHub syntax or file formats. Confirm
   with godot --help, a minimal probe script, or the Godot 4.7 documentation. If
   you cannot confirm it, write UNKNOWN and choose another approach.
4. Never invent vehicle facts. No component descriptions, no procedure text, no
   part functions, no torque or fluid values. Component names come from node
   names only. Pending data shows "No approved data".
5. Never describe an image or clip you did not view.

HARD RULES
1. Never push to main. Never merge any PR. Never force push or rewrite history
   or delete branches.
2. Never delete, skip, loosen or weaken a test. The integrity guard must pass.
   New tests go in tests/unit so CI counts them.
3. Never edit content/open-car/model.glb or any incoming file.
4. Application code makes no network calls. No new dependency unless MIT, BSD,
   Apache 2.0 or CC0, recorded in docs/dependencies.md.
5. Stay inside the tasks. No VR code. No video generation.
6. Small commits, format "demo N: what". Full test suite after every task.
7. Three real attempts per problem, then log BLOCKED with the error text and
   move on. Timebox each task to about 90 minutes.

TASK 1: ONE DEMO BRANCH
1. gh pr list and gh pr checks for PRs #1, #2 and #3. Save the output.
2. Create branch demo-build from overnight-build. Merge tutorial-flow and
   video-tool into it locally with ordinary merge commits, resolving conflicts
   by reading both sides. Do not discard either side's tests. Run the suite and
   the integrity guard after each merge. Push demo-build and open a draft PR
   into overnight-build. Read the CI result and fix only what the log shows.
3. Report the merge result, conflicts, and test counts before and after.

TASK 2: PRESENTER READY APP FLOW
1. The default launch path is: opening screen, then Tutorial or Experience.
   Experience loads the default package from config with no picker, unless the
   developer flag is set. Tutorial hands over to Experience on the same package.
2. Add a Presenter mode, on by a command line user argument and a key, that
   shows a small removable overlay with the current demo moment and the next
   shortcut. Keys: reset to start, next demo moment, fullscreen toggle, toggle
   tree panel, toggle info panel. Confirm key names do not clash with existing
   input. Document them in docs/presenter-guide.md.
3. Demo moments, in order, driven by existing features only: orbit and zoom;
   select from the tree; select by clicking the model; hide selected
   assemblies; isolate and restore; explode and reset; lesson library and a
   guided step; load second package through the picker from the developer
   menu; About screen credits; return to start. Captions for these moments
   describe how to use the app, not the vehicle. Write them in
   content/demo-captions.json and show them in the overlay.
4. Failure handling: a missing or invalid package, a missing video file, or an
   empty focus group shows a clear on screen message and never crashes or
   shows a blank panel. Hide controls that do nothing: if the Engine Bay focus
   group is empty, show its button disabled with the text "No engine group
   defined".
5. Tests with real input events for each moment. No test may bypass a handler.

TASK 3: DEFECT PASS
1. Read docs/evidence/screenshots/DEFECTS.md and OBSERVATIONS.md. For every
   item still open, fix it or leave it open with a reason. Include: attribution
   text showing Markdown markers, sparse main menu (add title, version and
   content status only), selected highlight clarity, exploded view clipping,
   any overlap at 1366 by 768.
2. Recapture screenshots with real input events at 1920 by 1080 and 1366 by
   768 for every demo moment. Inspect each PNG, write honest observations and
   defects in docs/evidence/demo-night/OBSERVATIONS.md, and mark each defect
   fixed only with a screenshot that proves it.

TASK 4: PERFORMANCE FOR THE DEMO LAPTOP
1. Windowed 1920 by 1080, project renderer, vsync on and vsync off, both GPUs,
   10 seconds idle and 10 seconds orbit, for open-car, then demo-car and
   test-assembly. Record frame interval average, p95 and max, draw calls,
   primitives, load time and memory counters with the machine spec. Confirm how
   each GPU was selected from Godot's startup output.
2. Report the first interactive frame time after launch for open-car.
3. Write docs/performance.md results with the vsync caveat. Optimise nothing. If
   the load time of open-car exceeds 3 seconds, say so and list what Godot
   reports as the cause. Do not guess.

TASK 5: EXPORTED APP, REALLY
1. Download the latest green CI artifact with gh run download to
   C:\dev\twin-artifact\latest. Extract the zip to a path outside the repo.
2. Verify with commands: file list, sizes, the smoke test, and a SHA-256 of the
   zip.
3. GUI check of the exported exe. Confirm from documentation or a probe how to
   capture a frame from a release export. If no supported option exists, add a
   dev only user argument that saves one viewport PNG after a set delay and
   quits, covered by tests. Run the exported exe windowed with it against the
   adjacent content folder, view the PNG and report. If the exe cannot render
   (black frame, crash), save the stderr and say so.
4. Test the swap: add a package folder beside the exe that the build did not
   contain (copy test-assembly under a new name) and load it through the
   picker or an argument with no rebuild. Report the result.
5. Add run_demo.bat and a README_DEMO.txt to the portable layout that CI builds:
   how to launch normally, how to launch in Presenter mode, how to load a new
   package, and what to do if the window is black. Keep claims to VERIFIED
   behaviour.

TASK 6: DEMO MATERIALS (docs only, DRAFT, every claim labelled)
1. docs/demo-script.md: a five minute script with timings that follows the demo
   moments, with what the presenter says and does, and the exact keys.
2. docs/presenter-runbook.md: pre flight checklist (power, display, resolution,
   GPU selection, package present, smoke test command, screenshots to compare),
   a failure table (black window, package error, slow frame) with the fix, and a
   fallback plan: a recorded screen capture of the same script. Record that
   capture with the app movie recorder if the 1920 by 1080 frame sequence path
   from the earlier task is CONFIRMED and an encoder exists. If not, mark
   BLOCKED and say what is missing.
3. docs/capability-brief.md: one page, only claims with an evidence file link:
   what it does, offline operation (network audit status stated honestly),
   content packages swap without rebuild, asset checker, tests and CI, licences,
   and a roadmap (T-90 content package, approval workflow, AR and VR as later
   phases). State plainly that the demo uses open unclassified data, a civilian
   vehicle as a stand in, and that no component text is customer approved.
4. docs/qa-prep.md: ten likely reviewer questions with honest answers drawn from
   the repo: data security, licences, who approves content, model supply,
   hardware needs, offline install, VR, maintenance, what is not done.
5. docs/customer-request.md: a draft letter listing what the customer must
   supply: authorised model, component list, approved text, classification and
   handling rules, target hardware, approver names.
6. docs/evidence-index.md: a table of every claim in the capability brief mapped
   to its evidence file, and every requirement with its status.

TASK 7: CONTENT HANDOFF FOR ME
1. Check that the curation workflow is complete: guide, CSV template,
   importer and applier tools. Run them against fixtures and the real package
   in a temporary copy, never writing descriptions.
2. Create docs/what-i-must-do.md: an exact checklist of the human inputs the
   demo still needs: engine bay node IDs to group, approved names and
   descriptions with source links, the tutorial and course script lines with
   sources, the oil change source choice, and the engine model decision, each
   with the file to edit and the command to run next.

TASK 8: FINAL REVIEW AND SCORECARD
1. Run the full suite, the integrity guard, all package audits, and save the
   output. Read gh pr checks for the demo-build PR.
2. Rebuild docs/traceability.md with status and evidence for every requirement.
3. Write a Demo Readiness Scorecard at the top of STATE.md: each demo moment
   marked READY (VERIFIED with evidence), PARTIAL or BLOCKED, with the reason,
   and the overall verdict stated in one sentence. Do not call the demo ready
   unless every moment is READY.
4. Push demo-build and paste the push output. Do not merge anything.

FINAL REPLY
1. Scorecard table.
2. Completed and VERIFIED, with evidence file names.
3. UNVERIFIED, BLOCKED and UNKNOWN items with reasons.
4. Commit hashes and PR links.
5. What I must do by hand, in order.