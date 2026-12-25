# Role launch and briefs

## Choosing models

A role is written `provider:model`, for example `codex:<model>` or `claude`. Omit the model to use that CLI's configured default. Resolution order is the skill arguments, then this section in the project instructions, then the defaults.

```markdown
## spec-settle-loop
author: codex
auditor: claude
experimenter: claude
rounds: 5
ledger: docs/spec-settlement
```

Defaults when nothing is configured:

| Role | Default |
|---|---|
| Auditor | The coordinating session model |
| Verifier | The auditor's model, in a fresh context. Not separately configurable. |
| Author | A different authorized model on the same provider when available. Use another provider only with explicit authorization. |
| Experimenter | Chosen when the first experiment is approved; default to the coordinating session model |

Model names change. Do not guess one that is not configured or named by the owner; use the CLI default and report which model ran.

## Launching a role

A role on the coordinating host's own provider runs as a fresh subagent through the host's delegation tool, using the configured model when permitted. A role on the other provider runs through [`scripts/run-role.sh`](scripts/run-role.sh), which wraps the non-interactive modes of the `codex` and `claude` CLIs:

```sh
scripts/run-role.sh <codex|claude> <model|-> <read|write> <workdir> <prompt-file> <output-file> [extra-writable-dir]
```

- `read` requests read-only tools. `write` lets it edit files under the working directory, plus the extra directory when given.
- The prompt is read from a file so the brief is recorded exactly. The role's final message is written to the output file.
- Codex roles run with approvals disabled, so a role cannot ask to leave its sandbox. The script's limits reduce the chance of a stray write; the Git check below is what detects one.
- A non-zero exit or an empty output file is a role failure.
- Use absolute paths and a fresh output filename. Keep prompt and output files in a private scratch directory outside the repository. Only the ledger and experiment evidence belong in the repository.

The other provider's CLI applies its own sandbox, permissions, and project-instruction loading. It shares no context with this session, so each brief must be complete on its own. Its prompt and the files it reads are sent to that provider; do not start a role on a provider the project's instructions do not permit for this material.

Before each role, capture HEAD, index, working tree changes and untracked file contents in a private local snapshot. Compare against that snapshot afterward, including already dirty files. Git status alone can miss edits. Any read-only change or author change outside scope is a role failure. Preserve user edits and report discrepancies. CLI flags alone cannot guarantee isolation. Use an isolated checkout when needed.

One writer at a time: never run the author while another role is running.

## Briefs

Each brief states the role, the absolute paths to read, the output format, and the rules below. Pass paths, not pasted spec text. Do not pass this session's opinions of the spec.

### Auditor

Give it: the scope file list, the project instructions and decision records, the ledger path, the snapshot diff since the previous round (from round two), and the finding schema from [LEDGER.md](LEDGER.md).

Rules to state:

- Read every scope file in full. Do not edit any file.
- From round two, first re-check each finding the ledger marks `addressed` or `rejected-by-author` against the current text, and report `resolved` or `still-open` with the reason. Judge the text, not the author's reply.
- Then review the whole scope along these angles: scope and boundaries; completeness; internal consistency, including indexes, cross-references, and diagrams; consistency with decision records and project instructions; feasibility and testability; authority, meaning owner decisions kept distinct from proposals; alignment with the stated product intent; and growth, meaning what could be removed or merged.
- Report only defects with a location and a concrete consequence. Do not pad. Do not restate earlier findings under new IDs.
- For each finding give a recommendation, and say when it needs an owner decision or an experiment instead of an edit.
- End with `AUDIT: complete` or `AUDIT: incomplete` and the reason, plus the count of requirements added and removed since the previous round where the spec numbers them.

### Verifier

Give it: the new findings and the scope file list. Do not give it the auditor's narrative.

Rules to state: try to disprove each finding by reading the cited text and its context. Return `confirmed`, `refuted`, or `unverified` per ID with one or two sentences of evidence. Do not change severity or wording, and do not add findings. Do not edit any file.

### Author

Give it: the scope file list, the project instructions and decision records, the confirmed author-routed findings with IDs, the owner's decisions from this round, and experiment results with evidence paths.

Rules to state:

- Edit only files in the scope. Do not commit, stage, or delete files.
- Address every listed ID. Reply per ID with `addressed` and what changed, or `rejected` and why.
- Make the smallest change that removes the defect. Prefer tightening or deleting to adding. A new mechanism needs the failure it prevents and how its benefit would be shown.
- Keep indexes, cross-references, and diagrams consistent with each change.
- Record an auditor suggestion as a proposal. Only the owner decisions supplied in this brief carry owner authority.
- Do not address findings that were not listed, and do not rewrite unaffected text.

### Experimenter

An experiment needs the owner's approval of a written request first. The request names the question, what will be installed and run, network access, cost, and the result that would change the spec. Approval covers that request only.

Give it: the approved request, an empty working directory outside the spec scope, and the evidence directory from [LEDGER.md](LEDGER.md#layout).

Rules to state:

- Do exactly what was approved. Use fabricated data. Do not read private records or installed applications.
- Save the scripts, the exact commands, tool and package versions, and raw output in the evidence directory. A result without saved evidence is not a result.
- Report what was observed, what was not tested, and whether a repeat run agreed. Do not edit the spec or recommend beyond what the observation supports.

If the approved experiment needs capabilities unavailable in the current environment, report the limitation and pause the experiment.
