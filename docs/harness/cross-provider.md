# Running a role on the other provider without T3 Code

When a role's slug belongs to the other provider and there is no `delegate_task` tool, run that provider's CLI. Split the slug as `<model>-<effort>`: `gpt-6.2-sol-high` is model `gpt-6.2-sol`, effort `high`. Write the brief to a temporary file. It stands on its own, because the other agent sees none of this conversation.

From Claude Code, a `gpt-*` role:

```bash
codex exec -m gpt-6.2-sol -c model_reasoning_effort=high -s read-only -C <repo> -o <result file> - < <brief file>
```

From Codex, a `claude-*` role:

```bash
cd <repo> && claude -p --model claude-opus-5-5 --effort high --permission-mode auto --disallowedTools Edit Write NotebookEdit < <brief file>
```

- **Always pass `-s` to Codex.** dstack's Codex config defaults to full access with no approvals.
- **Read-only roles** (reviews, judging): use the commands as written. Codex's sandbox enforces read-only and may block the network, so save what the role needs, such as `gh pr diff`, to a file and name it in the brief. Claude can still write through Bash, so say "do not edit files" in the brief and check `git status` afterward.
- **Roles that edit:** give the agent its own worktree. Use `-s workspace-write` for Codex, and drop `--disallowedTools` for Claude. Commit and push the result yourself, after reading the diff.
- **Long runs:** start the command in the background and read the result when it exits. Independent roles can run at the same time.
- **Failures:** if the CLI is missing, logged out or out of usage, run the role on the parent model and say so. Never retry with sandboxing or approvals turned off.
