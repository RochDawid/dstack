---
name: full-send
description: Do the task, open a PR, address the Codex review, and merge once it's clean.
disable-model-invocation: true
---

Do the task in the arguments, or the one in the conversation, and take it all the way to merged:

1. If you're on the default branch, sync it with `git pull --ff-only`, then create a branch. Otherwise work on the current one.
2. Do the work, commit, push, and open a PR.
3. Wait for the Codex review from `chatgpt-codex-connector`. It comments with findings, or reacts 👍 when it has none. In T3 Code, wait with `watch_pull_request`.
4. Address each finding: fix it, or reply on the PR saying why not. Push, comment `@codex review`, and wait again.
5. When the latest Codex review has no open findings and every check passes, merge with `gh pr merge <pr> --squash --delete-branch`. Deleting merged branches is required, not optional.
6. Clean up the branch. Confirm the PR reads merged (`gh pr view <pr> --json state`) and its head branch is gone from the remote (`git ls-remote --heads origin <branch>` prints nothing); if not, delete it with `git push origin --delete <branch>`. Switch to the default branch and delete the local branch with `git branch -d <branch>` before you prune: `-d` accepts a squash-merged branch while `origin/<branch>` still matches its tip, and `branch -D` stays blocked. Then run `git pull --ff-only` so the next thread starts from the merged work, and `git fetch --prune`. If you worked in a worktree, remove it with `git worktree remove <path>`, or leave that to T3 Code when it owns the worktree.

Never delete the default branch, a branch with an open PR, or an asset branch that PR bodies still link to, such as `pr-assets/*`.
