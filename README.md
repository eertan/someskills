# someskills

Three agent skills, each in a Codex and a Claude Code version. The Codex versions are at the top level. The Claude Code versions are in [`claude/`](claude).

- **Semi-factory** builds a software goal through GitHub issues, subagents and independent review.
- **Spec settle loop** audits and revises a written spec in bounded rounds.
- **Pseudo-Karpathy** runs budget-limited experiments against a measurable target.

## Codex skills

Copy each skill directory you want into `~/.agents/skills/`, keeping its supporting files together. For example, from this repository, if the destination does not already exist, run

```sh
mkdir -p ~/.agents/skills
cp -R pseudo-karpathy ~/.agents/skills/
```

### [Semi-factory](semi-factory/SKILL.md)

Coordinate a project through GitHub issues, isolated Git worktrees, independent review and integration. Requires Git, GitHub access and a Codex host with subagents for delivery. The GitHub CLI can supply missing tracker operations. Agree on allowed remote actions before starting.

- `$semi-factory status` inspects existing progress without making changes.
- `$semi-factory resume` continues the selected project.
- `$semi-factory Implement the CSV export described in docs/spec.md` starts a goal.

### [Spec settle loop](spec-settle-loop/SKILL.md)

Run `$spec-settle-loop docs/spec.md` to audit and revise a draft in up to five rounds. An independent verifier checks findings before the author edits. The coordinator records decisions and unresolved findings in a ledger. Use a Git checkout with fresh subagent contexts. Cross-provider runs require Bash, the corresponding authenticated CLI and permission to share project material with that provider.

### [Pseudo-Karpathy](pseudo-karpathy/SKILL.md)

Run `$pseudo-karpathy "Reduce p95 latency below 200 ms while passing all tests" "2 CPU-hours, local only, USD 0"` to compare small experiments and confirm the best result on held-out inputs. Supply a measurable target and enforceable limits. The skill describes how to account for usage. It does not include a metering service.

## Claude Code skills

Copy each skill directory you want into `~/.claude/skills/`, keeping its supporting files together. For example, from this repository, if the destination does not already exist, run

```sh
mkdir -p ~/.claude/skills
cp -R claude/pseudo-karpathy ~/.claude/skills/
```

These skills start only when you type their command.

### [Semi-factory](claude/semi-factory/SKILL.md)

Coordinate a project through GitHub issues, background coding and review subagents, and integration. Requires Git and an authenticated GitHub CLI. **Typing the command with a goal or `resume` authorizes Claude to create a private repository if needed, and to push, open pull requests and merge in the goal's repository without asking each time.** It asks before spending money, using credentials or making anything public. Read "Authority" in the skill before starting.

- `/semi-factory status` inspects existing progress without making changes.
- `/semi-factory resume` continues the existing goal.
- `/semi-factory Implement the CSV export described in docs/spec.md` starts a goal.

### [Spec settle loop](claude/spec-settle-loop/SKILL.md)

Run `/spec-settle-loop docs/spec.md` to audit and revise a draft in up to five rounds. An independent verifier checks findings before the author edits, and you decide product questions. Works best in a Git checkout. Only Claude models are used by default. Adding `author=codex` requires Bash and an authenticated Codex CLI, and shares the spec with that provider.

### [Pseudo-Karpathy](claude/pseudo-karpathy/SKILL.md)

Run `/pseudo-karpathy "Reduce p95 latency below 200 ms while passing all tests" "2 CPU-hours, local only, USD 0"` to compare small experiments and confirm the best result on held-out inputs. Supply a measurable target and enforceable limits. The skill describes how to account for usage. It does not include a metering service.

## License

[MIT](LICENSE)
