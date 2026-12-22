---
name: full-send
description: Do the task, open a PR, address the Codex review, and merge once it's clean.
disable-model-invocation: true
---

Do the task in the arguments, or the one in the conversation, and take it all the way to merged:

1. If you're on the default branch, sync it with `git pull --ff-only`, then create a branch. Otherwise work on the current one.
2. Do the work, commit, push, and open a PR.
3. Wait for the Codex review from `chatgpt-codex-connector`. It comments with findings, or reacts 👍 when it has none. In T3 Code, wait with `watch_pull_request`. Elsewhere, note the time with `date -u +%FT%TZ` before you open the PR or ask for another review, and run this in the background with that time as `since`. It prints the bot's answer, or nothing after 20 minutes:
   ```bash
   pr=<pr> since=<time>
   new="select(.user.login == \"chatgpt-codex-connector[bot]\" and (.submitted_at // .created_at) > \"$since\")"
   for _ in $(seq 40); do
     out=$(gh api "repos/{owner}/{repo}/pulls/$pr/reviews" --paginate --jq ".[] | $new | \"review \\(.html_url)\""
       gh api "repos/{owner}/{repo}/issues/$pr/reactions" --paginate --jq ".[] | $new | select(.content == \"+1\") | \"no findings\""
       gh api "repos/{owner}/{repo}/issues/$pr/comments" --paginate --jq ".[] | $new | select(.body | contains(\"codex-review-receipt\")) | .body")
     [ -n "$out" ] && echo "$out" && break; sleep 30
   done
   ```
   If nothing came, say so and don't merge.
4. Address each finding: fix it, or reply on the PR saying why not. Style and naming nits get a reply, not a commit, because each new commit starts another review. If you pushed fixes, comment `@codex review` and wait again. Stop after three reviews in total: if the third still has findings that need a code change, don't merge. Leave the PR open and report what's left.
5. When every finding in the latest Codex review is fixed or answered, no fix is waiting for a review, and every check passes, merge with `gh pr merge <pr> --squash --delete-branch`. Deleting merged branches is required, not optional. If GitHub refuses because the branch is behind, run `gh pr update-branch <pr>`, wait for the checks, and merge; that needs no new review unless you had to resolve conflicts.
6. Clean up the branch. Confirm the PR reads merged (`gh pr view <pr> --json state`). If you worked in a worktree, go to the repo's main checkout and remove the worktree with `git worktree remove <path>`, because git won't delete a branch a worktree has checked out. Otherwise switch to the default branch. Then delete the local branch, with `git branch -d <branch>`, unless `gh` already did: `-d` accepts a squash-merged branch only while `origin/<branch>` still matches its tip, and both `fetch --prune` and a remote delete remove that ref, while `branch -D` stays blocked. Then confirm the head branch is gone from the remote (`git ls-remote --heads origin <branch>` prints nothing), and delete it with `git push origin --delete <branch>` if not. Run `git pull --ff-only` so the next thread starts from the merged work, then `git fetch --prune`.

Never delete the default branch, a branch with an open PR, or an asset branch that PR bodies still link to, such as `pr-assets/*`.
