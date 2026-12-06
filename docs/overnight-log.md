
# Overnight build log

Started: 2026-12-07 (Asia/Calcutta). Permissions approved: all listed permissions. Initial verbatim brief saved to docs/overnight-brief.md before other work.

[2026-12-07 01:37:22 +05:30] Step 0 — preserve brief and establish working branch.
Changed: copied the attached brief verbatim; created append-only log and evidence folder; recorded permissions and doc-read evidence; cleared stale merge-operation metadata without changing index/worktree diffs; created branch overnight-build from main.
Commands: Copy-Item attachment to docs/overnight-brief.md; harmless PowerShell/Python/Godot/Git permission checks; git merge --quit; git switch -c overnight-build main.
Result: VERIFIED. Godot 4.7.2, Python 3.13.0a6 and PowerShell 7.7.0 ran; branch points to the same base commit as main; gh is absent. The pre-existing staged README and all unstaged changes were preserved.
Evidence: docs/evidence/permissions.txt; docs/evidence/step0-branch.txt; docs/evidence/step0-docs-read.txt.
Commit: pending.
