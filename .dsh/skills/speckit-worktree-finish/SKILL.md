---
name: speckit-worktree-finish
description: Push the feature branch, open a PR, wait for CI, reviews and the merge without deadlines, then clean up
---

# Finish Feature Worktree

Deliver the accepted feature via PR and clean up the worktree, or discard it in **abandon** mode. Select **abandon** mode when user input contains `abandon`, `放弃`, or `中断`.

## Preconditions

- Resolve `WORKTREE_PATH` (`git rev-parse --show-toplevel`), `BRANCH_NAME` (`git rev-parse --abbrev-ref HEAD`), and `MAIN_WORKTREE` (first `worktree` line of `git worktree list --porcelain`). Stop when `WORKTREE_PATH` equals `MAIN_WORKTREE`.
- Verify the segment of `BRANCH_NAME` after the last `/` matches `^[0-9]{3,}-`, and set `FEATURE_DIR=specs/<segment>/`. Stop and report `BRANCH_NAME` when it fails to match.

## Deliver Mode

Require explicit user acceptance before starting, and run inside `WORKTREE_PATH`:

1. Satisfy the delivery gate in `.specify/constitution.md` Principles II and IV (`pnpm format && pnpm run full-check`, plus isolated real-device verification when frontend or host-communication behavior changed) and fix any failures. Add an entry under `## Unreleased` in `CHANGELOG.md` if missing.

2. Sync the base branch:
   ```sh
   .specify/scripts/sync-baseline.sh --json
   ```
   - `MERGED=true`: re-run `pnpm format && pnpm run full-check`.
   - Exit 3: resolve merge conflicts, commit, and rerun until exit 0.
   - Exit 1: report the error and stop.

3. Commit remaining changes using a Conventional Commit message.

4. Check spec number uniqueness:
   ```sh
   .specify/scripts/check-spec-number.sh --json
   ```
   - Exit 4: report `CONFLICTS` and stop.
   - Exit 1: report the error and stop.

5. Push the branch. Open a PR and record `<PR>` only when no open PR exists for `<BRANCH_NAME>`, and reuse the existing `<PR>` on restarts from step 6 or 7:
   ```sh
   git push -u origin "<BRANCH_NAME>"
   gh pr create --fill --base main   # first run only; skip when <PR> already exists
   ```

6. Run the CI wait as a background job with no deadline. Keep at most one wait job active at a time:
   ```sh
   .specify/scripts/wait-pr-checks.sh "<PR>"
   ```
   On non-zero exit, inspect the failed check output or `gh pr checks "<PR>"`, fix the issue, and restart from step 2.

7. Run the merge and feedback wait as a background job. Leave merging the PR to the reviewer:
   ```sh
   .specify/scripts/wait-pr-merge.sh "<PR>"
   ```
   - `MERGED`: run Cleanup with `--merged`.
   - `CLOSED ...`: report and stop.
   - `CONFLICTING`: restart from step 2.
   - `FEEDBACK`: inspect `gh pr view "<PR>" --json reviews,comments`, apply changes, and restart from step 2.

## Abandon Mode

Confirm with the user that uncommitted and unpushed work in `WORKTREE_PATH` will be discarded, then run Cleanup with `--abandon`. On exit 5, report `WARNINGS`.

## Cleanup

1. Switch the session working directory to `MAIN_WORKTREE`, which is the first entry of `git worktree list --porcelain`.
2. Sync `main`. Report stderr on non-zero exit and continue:
   ```sh
   .specify/scripts/sync-main.sh --json --prepare
   ```
3. Remove the worktree and branches:
   ```sh
   .specify/scripts/finish-worktree.sh --json --merged --path "<WORKTREE_PATH>"   # deliver
   .specify/scripts/finish-worktree.sh --json --abandon --path "<WORKTREE_PATH>"  # abandon
   ```
   In deliver mode, when the script refuses removal due to uncommitted changes, unpushed commits, or merge state, report the reason and stop. Keep the worktree intact and forbid forced removal.
4. Report the PR URL or discarded branch, cleanup status, and any `STASHED`, `TEMP_BRANCH`, `WARNINGS`, or sync failure.
