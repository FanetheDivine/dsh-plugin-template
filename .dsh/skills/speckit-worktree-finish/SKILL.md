---
name: speckit-worktree-finish
description: Push the feature branch, open a PR, wait for CI, reviews and the merge without deadlines, then clean up
---

# Finish Feature Worktree

Deliver the accepted feature via PR and clean up the worktree, or discard it in **abandon** mode (triggered by `abandon` / `放弃` / `中断`).

## Deliver Mode

Require explicit user acceptance before starting; run inside `WORKTREE_PATH`:

1. Run `pnpm format && pnpm check` and fix any failures. Add an entry under `## Unreleased` in `CHANGELOG.md` if missing.

2. Sync base:
   ```sh
   .specify/scripts/sync-baseline.sh --json
   ```
   - `MERGED=true`: re-run `pnpm format && pnpm check`.
   - Exit 3 (merge conflicts): resolve conflicts, commit, and rerun until exit 0.
   - Exit 1: report error and stop.

3. Commit any remaining changes (Conventional Commit message).

4. Check spec number uniqueness:
   ```sh
   .specify/scripts/check-spec-number.sh --json
   ```
   - Exit 4: report `CONFLICTS` and stop without pushing.
   - Exit 1: report error and stop.

5. Push and open PR, recording `<PR>`:
   ```sh
   git push -u origin "<BRANCH_NAME>"
   gh pr create --fill --base main
   ```

6. Run CI wait as a background job (no deadline; run at most one wait job at a time):
   ```sh
   gh pr checks "<PR>" --watch --fail-fast --interval 15
   ```
   On non-zero exit, inspect `gh pr checks "<PR>"`, fix, and restart from step 2.

7. Run merge/feedback wait as a background job (do not merge the PR yourself):
   ```sh
   base=$(gh pr view "<PR>" --json reviews,comments --jq '(.reviews | length) + (.comments | length)')
   start=$(date +%s)
   while :; do
     snapshot=$(gh pr view "<PR>" --json state,mergedAt,mergeable,reviewDecision,reviews,comments --template '{{.state}}|{{if .mergedAt}}{{.mergedAt}}{{else}}none{{end}}|{{.mergeable}}|{{.reviewDecision}}|{{len .reviews}}|{{len .comments}}')
     IFS='|' read -r state merged_at mergeable review_decision reviews comments <<<"$snapshot"
     if [[ "$state" == "MERGED" ]]; then echo MERGED; break; fi
     if [[ "$state" == "CLOSED" ]]; then echo "CLOSED $merged_at"; break; fi
     if [[ "$mergeable" == "CONFLICTING" ]]; then echo CONFLICTING; break; fi
     if [[ "$review_decision" == "CHANGES_REQUESTED" ]]; then echo FEEDBACK; break; fi
     if (( reviews + comments > base )); then echo FEEDBACK; break; fi
     if (( $(date +%s) - start < 300 )); then sleep 10; else sleep 30; fi
   done
   ```
   - `MERGED`: run Cleanup (`--merged`).
   - `CLOSED ...`: report and stop without cleanup.
   - `CONFLICTING`: restart from step 2.
   - `FEEDBACK`: read `gh pr view "<PR>" --json reviews,comments`; apply fixes/changes, restart from step 2 (or push and restart from step 6).

## Abandon Mode

Confirm with the user that uncommitted and unpushed work in `WORKTREE_PATH` will be discarded, then run Cleanup (`--abandon`). On exit 5, report `WARNINGS`.

## Cleanup

1. Switch the session working directory to `MAIN_WORKTREE` (first entry of `git worktree list --porcelain`).
2. Sync `main` (report stderr if non-zero and continue):
   ```sh
   .specify/scripts/sync-main.sh --json --prepare
   ```
3. Remove the worktree and branches:
   ```sh
   .specify/scripts/finish-worktree.sh --json --merged --path "<WORKTREE_PATH>"   # deliver
   .specify/scripts/finish-worktree.sh --json --abandon --path "<WORKTREE_PATH>"  # abandon
   ```
4. Report the PR URL (or discarded branch) and cleanup status, plus any `STASHED`, `TEMP_BRANCH`, `WARNINGS`, or sync failure.
