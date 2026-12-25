# someskills

Three skills for [Codex](codex/) and [Claude Code](claude/). Use [Semi-factory](#semi-factory) to deliver a software project, [Spec settle loop](#spec-settle-loop) to review a draft specification, or [Pseudo-Karpathy](#pseudo-karpathy) to test improvements within a budget.

## Installation

From the repository root, run the commands for your platform. These examples install `pseudo-karpathy`. Substitute `semi-factory` or `spec-settle-loop` to install another skill. Copy the whole directory so supporting files stay together. If you already have a copy, check for local edits first.

**Codex**

```sh
mkdir -p ~/.agents/skills
cp -R codex/pseudo-karpathy ~/.agents/skills/
```

**Claude Code**

```sh
mkdir -p ~/.claude/skills
cp -R claude/pseudo-karpathy ~/.claude/skills/
```

## Skills

Enter these examples in your agent session. Codex uses `$` and Claude Code uses `/`.

### Semi-factory

Turn a goal into GitHub issues, assign implementation and independent review to subagents, and track progress through integration. Delivery requires Git, GitHub access and subagent support.

**Before starting or resuming**, check the [platform differences](#platform-differences). In Claude Code, either action authorizes pushes and merges in the goal's private repository.

| Action | [Codex](codex/semi-factory/SKILL.md) | [Claude Code](claude/semi-factory/SKILL.md) |
| --- | --- | --- |
| Check progress without making changes | `$semi-factory status` | `/semi-factory status` |
| Start a goal | `$semi-factory Implement CSV export per docs/spec.md` | `/semi-factory Implement CSV export per docs/spec.md` |
| Continue an existing goal | `$semi-factory resume` | `/semi-factory resume` |

### Spec settle loop

Audit and revise a written specification in a Git checkout. An auditor flags defects, a verifier checks each finding, and an author revises the draft. You decide open product questions. A ledger tracks decisions and unresolved findings across rounds. The default limit is five rounds.

- [Codex](codex/spec-settle-loop/SKILL.md) · `$spec-settle-loop docs/spec.md`
- [Claude Code](claude/spec-settle-loop/SKILL.md) · `/spec-settle-loop docs/spec.md`

### Pseudo-Karpathy

Give the agent a measurable target and a budget. It tests each idea on a small sample, evaluates promising changes on more data, and uses held-out inputs for independent confirmation when available. The skill tracks usage but includes no metering service. It skips jobs whose costs it cannot bound.

- [Codex](codex/pseudo-karpathy/SKILL.md) · `$pseudo-karpathy "Reduce p95 latency below 200 ms while passing all tests" "2 CPU-hours, local only, USD 0"`
- [Claude Code](claude/pseudo-karpathy/SKILL.md) · `/pseudo-karpathy "Reduce p95 latency below 200 ms while passing all tests" "2 CPU-hours, local only, USD 0"`

## Platform differences

| Feature | Codex | Claude Code |
| --- | --- | --- |
| Semi-factory permissions | Uses existing approvals and asks for missing permissions before acting. | A goal or `resume` grants standing permission to create a private repository if needed, manage issues, push branches, open pull requests and merge. Public writes require approval. |
| GitHub access for Semi-factory | Uses available GitHub tools and falls back to authenticated `gh` for missing operations. | Requires authenticated `gh` to start or resume a goal. |
| Spec settle loop roles | Prefers a different authorized model from the same provider for the author. Checks changes against local snapshots. | Uses Claude models by default and includes a [snapshot script](claude/spec-settle-loop/scripts/snapshot.sh) to check changes. |

For either platform, running a role through another provider requires Bash and that provider's authenticated CLI. The provider receives the prompt and project material the role reads. Confirm permission to share those files before enabling a cross-provider role such as `author=codex` in Claude Code.

## Acknowledgments

Semi-factory’s planning workflow draws on a personal fork of [Matt Pocock’s engineering skills](https://github.com/mattpocock/skills). Both versions work independently.

The collection is an optional companion on both platforms. When installed, the coordinator consults `to-spec` and `to-tickets`, coders use `implement`, `tdd` and `diagnosing-bugs` as needed, and reviewers consult `code-review`. Semi-factory uses its built-in guidance for any missing skills. In Claude Code, the coordinator also consults `handoff`.

On both platforms, Spec settle loop can suggest `grilling`, `grill-with-docs` or `wayfinder` when the intent behind a spec is still open.

## License

[MIT](LICENSE)
