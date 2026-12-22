<p align="center">
  <img src="assets/icon.svg" width="96" height="96" alt="dstack">
</p>

<h1 align="center">dstack</h1>

<p align="center">
  My skills and agent-harness config, shared by Claude Code and Codex.<br>
  One folder of skills, one install script, settings you apply once.
</p>

---

## Install

```bash
git clone git@github.com:RochDawid/dstack.git ~/dstack   # or anywhere else
~/dstack/install.sh
```

`install.sh` links `~/.dstack` to the clone, then symlinks each skill into `~/.claude/skills/` (Claude Code) and `~/.agents/skills/` (Codex), and links the global instructions and pstack's subagents. It's safe to re-run, and you need to after adding or removing a skill. Editing a skill takes effect immediately because the files are linked, not copied.

Everything refers to dstack as `~/.dstack`, so the clone can live anywhere. To switch to another clone, run that clone's `install.sh`. Whatever branch the linked clone has checked out is live in every session.

[T3 Code](https://github.com/pingdotgg/t3code) and [ATC](https://github.com/RochDawid/atc) are optional. Without them, roles on the other provider run through its CLI (`docs/harness/cross-provider.md`), and `chief-of-staff` works from `gh` and its own subagents.

**Upgrading from a clone at `~/.t3/projects/dstack`:** pull there and run its `install.sh` once, so the old links move to `~/.dstack`. Then point the statusline at the new path:

```bash
(umask 077; jq '.statusLine.command = "~/.dstack/config/statusline.sh"' ~/.claude/settings.json > ~/.claude/s.json && mv ~/.claude/s.json ~/.claude/settings.json)
```

After that you can switch to another clone. If you use ATC, keep the old clone: ATC reads `pstack-models.md` from that path.

### One-time settings

`install.sh` doesn't touch harness settings. Apply them once per machine. The `umask 077` keeps your settings file private to you:

```bash
# Claude Code: merge config/claude-settings.json into your settings
(umask 077; jq -s '.[0] * .[1]' ~/.claude/settings.json config/claude-settings.json > ~/.claude/s.json && mv ~/.claude/s.json ~/.claude/settings.json)
```

The merge replaces your `permissions.deny` list with dstack's, so add rules of your own back afterwards. It can't remove keys, so if you applied the settings when they still used `bypassPermissions`, also delete the flag that skips its warning:

```bash
(umask 077; jq 'del(.skipDangerousModePermissionPrompt)' ~/.claude/settings.json > ~/.claude/s.json && mv ~/.claude/s.json ~/.claude/settings.json)
```

For Codex, paste `config/codex-config.toml` into `~/.codex/config.toml`.

If you installed with the old `bin/dstack`, also remove its guard hook, whose script no longer exists:

```bash
(umask 077; jq 'if .hooks.PreToolUse then .hooks.PreToolUse |= map(select(all(.hooks[]?; .command | test("dstack/config/hooks/") | not))) else . end' \
  ~/.claude/settings.json > ~/.claude/s.json && mv ~/.claude/s.json ~/.claude/settings.json)
rm ~/.codex/hooks.json   # it held only the dstack hook; check first if you added your own
```

| | Claude Code | Codex |
| --- | --- | --- |
| Model | `opus[1m]` (Opus 5.5, 1M context) | `gpt-6.2-sol` (500K context) |
| Effort | medium | medium |
| Permissions | `auto`: a classifier reviews risky actions, after a `permissions.deny` list | `approval_policy = "never"`, `danger-full-access`, with `config/codex.rules` |
| Statusline | `config/statusline.sh`: model · effort │ dir │ branch* │ #PR │ context bar │ cost | built-in items, the same set |
| Commit attribution | off | none by default |

Both deny lists block force pushes (`--force-with-lease` is allowed), `reset --hard`, `git clean`, `branch -D`, `checkout .` / `restore .`, stash drops, history rewrites, and `rm -rf` on `/`, `~` or `..`. Claude Code's list also blocks reading `~/.ssh` and `~/.aws`. Remote branch deletes are allowed, because merged branches must be deleted: the lists block only deleting `main` or `master`. Neither harness can check whether a branch's PR has merged, so the merge steps in `full-send` and `chief-of-staff` carry that rule. Codex rules only match a command's leading words, so they catch `git push origin --delete main` but not `git push -u origin --delete main`, and `git reset --hard` but not `git -C <dir> reset --hard`. Codex ignores symlinked rules files, so `install.sh` copies `config/codex.rules` to `~/.codex/rules/dstack.rules`. Re-run it after editing the rules.

## Layout

| Path | What it is |
| --- | --- |
| `skills/<name>/` | Every skill, mine and vendored, in one flat folder. |
| `agents/` | pstack's subagents (`poteto-agent`, `comment-sicko`), linked into `~/.claude/agents/`. |
| `docs/harness/` | How pstack's Cursor names map to Claude Code (`claude-code.md`, from upstream) and to Codex (`codex.md`, mine), and how to run a role on the other provider without T3 Code (`cross-provider.md`, mine). |
| `docs/guide/`, `docs/pstack-README.md` | pstack's guide and README, which `poteto-help` links to. |
| `global/AGENTS.md` | Global instructions, linked as `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md`. |
| `global/pstack-models.md` | pstack's per-role models, linked into `~/.claude/rules/`. `/setup-pstack` rewrites it. |
| `config/` | The statusline, the Codex rules, and the one-time settings. |
| `licenses/` | Upstream licenses for the vendored skills. |
| `AGENTS.md`, `CLAUDE.md` | Instructions for agents working on this repo. Not installed globally. |

The repo root keeps pstack's layout (`skills/`, `agents/`, `docs/`), so pstack's relative links, such as `../../docs/guide/...`, resolve without changes.

## Skills

| Source | Skills | Vendored at |
| --- | --- | --- |
| [pstack](https://github.com/cursor/plugins/tree/main/pstack) | All 60. Start rigorous work with `/poteto-mode`; ask `/poteto-help` when unsure. | `aa9d1df` |
| [Cursor team kit](https://github.com/cursor/plugins/tree/main/cursor-team-kit) | All 18: `fix-ci`, `loop-on-ci`, `review-and-ship`, `new-branch-and-pr`, `get-pr-comments`, `deslop`, `what-did-i-get-done`, … | `aa9d1df` |
| [find-skills](https://github.com/vercel-labs/skills) | `find-skills` | `fc1cc73` |
| Mine | `chief-of-staff`: the agent behind [ATC](https://github.com/RochDawid/atc)'s Chief panel. Briefs you, triages GitHub issues, starts and steers agents, through T3 when it's installed. Also `full-send` and `repro-first`. | |

Local edits to vendored files, to re-apply after a refresh: `agents/poteto-agent.md` says `model: opus`, because upstream's Cursor slug there is not a Claude Code model. `skills/poteto-mode/playbooks/shipping.md` step 4 merges with `--delete-branch` and deletes a surviving head branch, per the merged-branches rule in `global/AGENTS.md`.

### Adding or updating a skill

- **Your own:** create `skills/<name>/SKILL.md`, then run `install.sh`.
- **From upstream:** copy the skill folder into `skills/`, run `install.sh`, and update the table above.
- **Refreshing upstream:** clone the source and copy its skill folders over the ones in `skills/`. Delete a skill folder first so files upstream removed go too. Review the result with `git diff`, keep or revert your local edits, then update the "Vendored at" commit. For example:

  ```bash
  git clone --depth 1 https://github.com/cursor/plugins /tmp/cursor-plugins
  cp -R /tmp/cursor-plugins/pstack/skills/* skills/
  cp -R /tmp/cursor-plugins/pstack/docs/guide docs/
  cp /tmp/cursor-plugins/pstack/docs/harness/claude-code.md docs/harness/
  cp /tmp/cursor-plugins/pstack/README.md docs/pstack-README.md
  cp /tmp/cursor-plugins/pstack/agents/*.md agents/
  cp -R /tmp/cursor-plugins/cursor-team-kit/skills/* skills/
  git diff --stat
  ```
