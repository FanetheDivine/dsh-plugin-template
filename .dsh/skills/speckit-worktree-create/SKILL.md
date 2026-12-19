---
name: speckit-worktree-create
description: Create a <type>/<NNN>-<short-name> branch in a nested worktree at worktrees/<NNN>-<name>
---

# Create Feature Worktree

Create a feature branch and nested worktree at `worktrees/<NNN>-<short-name>`, then continue with `/speckit-specify`.

## Steps

1. Pick a branch type (`feat`, `fix`, `refactor`, `docs`, `test`, `chore`) and a 2-4 word kebab-case short name from the feature description.

2. Sync the primary checkout (always run, even inside an existing worktree):

   ```sh
   .specify/scripts/sync-main.sh --json
   ```

   - Exit 0: continue.
   - Exit 2: report stderr and ask the user to fix the primary checkout, then stop.
   - Exit 1: report stderr and stop.

3. Run from the repository root (pass `--base-ref` only when the user requests a specific base):

   ```sh
   .specify/scripts/create-worktree.sh --json --type "<type>" --short-name "<short-name>"
   ```

   - If `IN_WORKTREE` is `true`, reuse the current worktree.
   - On failure, report the error and stop.

4. Switch the session working directory to `WORKTREE_PATH` (or make all paths relative to it), report `BRANCH_NAME` and `WORKTREE_PATH`, then run `/speckit-specify`.
