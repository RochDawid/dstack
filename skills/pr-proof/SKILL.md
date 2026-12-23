---
name: pr-proof
description: Show in a pull request that the change works, with the screenshot, recording, text or output that suits it, attached so it displays. Use every time you open a PR or write or edit its description, including at the end of a fix or a feature.
---

# PR proof

A reviewer should see that the change works without checking out the branch. Capture the proof before you open the PR, and put it in the description.

## Pick the proof

| The change | Show |
| --- | --- |
| Looks different standing still: layout, color, spacing | Screenshots, before and after |
| Shows only over time: motion, timing, anything intermittent | A recording. For a bug, one before and one after. |
| Wording only | The old and new text, in a table or a `diff` block. No screenshots, even when the text is on a page. |
| What a command, API or log prints | The real output, before and after, in code blocks. No screenshots. |
| Nothing visible: a refactor, a dependency | The check you ran and its result |
| Can't be seen from here: a real device, production | What you did check, then plainly what you didn't and how to check it |

Measurements can go next to a picture or a recording, but they don't replace it.

## Capture it

- **Before** is the base branch with the same page, data, size and steps. `git archive <base> | tar -xf - -C <temp dir>` gets you a copy without touching your work.
- Use the project's own browser tool. Playwright records with `recordVideo: { dir, size }` on a new context, and the file is complete once the context closes.
- Record in real time and cover all of it: an animation in both directions, or at least two rounds of something that repeats.
- Look at each screenshot, and at a few frames of each recording, before you attach it.
- Keep the files in a temporary directory. Never commit them to the PR's branch.

## Attach it

```bash
gh pr create --title "<title>" --body-file <dir>/body.md --attach <dir>/before.png --attach <dir>/after.png
```

- In the body, write `![what it shows](./before.png)`. `gh` swaps the path for the uploaded file. It doesn't do that for `<img>` tags.
- Screenshots and recordings can both sit side by side in a table. A recording plays only when `![](./after.webm)` has a table cell or a paragraph to itself. With a label or other text in there, it turns into a link.
- For a PR that's already open, use `gh pr edit --attach`.

If `gh pr create --help` doesn't list `--attach`, `gh` is older than 2.99. Push the images to a branch of their own, without touching your checkout, and link them by commit:

```bash
export GIT_INDEX_FILE=$(mktemp -u)
for f in before.png after.png; do
  git update-index --add --cacheinfo "100644,$(git hash-object -w "<dir>/$f"),$f"
done
sha=$(git commit-tree "$(git write-tree)" -m "Images for <branch>")
unset GIT_INDEX_FILE
git push origin "${sha}:refs/heads/pr-assets/<branch>"  # zsh misreads $sha:r without the braces
echo "![what it shows](https://github.com/<owner>/<repo>/blob/${sha}/before.png?raw=true)"
```

Link the commit, not the branch, and leave the branch in place. Videos don't play from such a link: convert them to GIF if `ffmpeg` is installed, or else show stills of the key moments. Tell the user that upgrading `gh` fixes this.

If you couldn't capture or attach something, say so in the description.
