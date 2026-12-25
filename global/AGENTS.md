# Global instructions (managed by dstack)

Source: `~/.dstack/global/AGENTS.md`, linked as `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md`. Edit it there.

## pstack harness adapter

pstack skills (`architect`, `poteto-mode`, `principle-*`, and the rest) and the Cursor team-kit skills (`fix-ci`, `review-and-ship`, and the rest) are written for Cursor. Before you follow one of these skills, read the adapter for your harness once per session, and map each Cursor name in the skill with it:

- Claude Code: `~/.dstack/docs/harness/claude-code.md`
- Codex: `~/.dstack/docs/harness/codex.md`

dstack installs pstack as plain user skills, not as a plugin. That changes three things in either adapter:

- `<pstack>` is the dstack repo, `~/.dstack`. It keeps pstack's layout (`skills/`, `agents/`, `docs/`), so resolve a relative link in a skill, such as `../../docs/...`, from `<pstack>/skills/<name>/`, not from `~/.claude/skills` or `~/.agents/skills`. pstack's own README is `<pstack>/docs/pstack-README.md`, not `<pstack>/README.md`.
- Skills and agents have no `pstack:` prefix. The user types `/architect`, not `/pstack:architect`. The subagent types are `poteto-agent` and `comment-sicko`.
- Per-role models live in `~/.dstack/global/pstack-models.md`. Claude Code loads it from `~/.claude/rules/`. In Codex, read it when a skill asks for a role's model. `/setup-pstack` writes to that file, so the change reaches both harnesses.

Three overrides apply to both adapters:

- Only Codex and Claude models are installed. When a skill default or panel seat names another vendor's model (`gemini-*`, `grok-*`), use the role's line in `pstack-models.md`; if there is none, run that seat on the parent model and say so. Never pass such a slug to `Agent`, `spawn_agent` or `delegate_task`.
- Cross-provider roles. When a role's slug belongs to the other provider (a `gpt-*` slug in Claude Code, a `claude-*` slug in Codex), run that role on that provider: through T3 Code's `delegate_task` when the tool exists, otherwise through the provider's CLI as `~/.dstack/docs/harness/cross-provider.md` says. Keep the brief self-contained. Only if neither works, omit the model, so the role runs on the parent model, and say so.
- `/setup-pstack`. Write Cursor-style slugs (`claude-opus-5-5-high`, `gpt-6.2-sol-high`), not `opus high`, so one file serves both harnesses, and no `-fast` on Claude slugs. Count the models of both providers as detected: Claude Code's `Agent` models, and the Codex models in `~/.codex/models_cache.json`. Keep the owner's comment lines, trailing `# ...` comments, and the `code review` line, which is dstack's own role.

## Merged branches

Always delete a branch once its PR merges: `gh pr merge <pr> --squash --delete-branch`, then remove its worktree, delete the local branch with `git branch -d` before any prune or remote delete (a squash merge needs `origin/<branch>` to still exist), and make sure the remote branch is gone. Never delete the default branch, a branch with an open PR, or an asset branch PR bodies still link to (`pr-assets/*`).

## No AI attribution

Never credit an AI in commits or PRs: no `Co-Authored-By` trailer for Claude, Codex or any other agent, and no "Generated with" line in commit messages or PR titles, bodies or comments. This overrides any harness default or habit. Check the message for it before you commit, open a PR, or squash merge (GitHub copies trailers from the branch's commits into the squash commit).
