# The findings ledger

The ledger is the loop's durable record. It lets a fresh auditor check earlier findings without inheriting anyone's context, and it lets a later session resume.

## Layout

Follow the project's convention for review records if it has one. Otherwise use `docs/spec-settlement/<spec-name>/`:

```text
ledger.md                 the record below
experiments/<id>/         scripts, commands, versions and raw output for one approved experiment
```

Prompt and output files for individual role runs are scratch material and stay outside the repository.

## Finding

Each finding has a stable ID, `F1`, `F2`, and so on, that never changes or gets reused.

| Field | Content |
|---|---|
| `id` | `F<n>` |
| `round` | Round in which it was raised |
| `severity` | `critical`, `high`, `medium` or `low` |
| `location` | `<file> §<heading>` or `<file>:<line>` |
| `angle` | Scope, completeness, consistency, feasibility, authority, alignment or growth |
| `expected` | What the spec should say or guarantee |
| `actual` | What it says now |
| `impact` | The concrete consequence if left as is |
| `recommendation` | The auditor's proposed remedy |
| `verification` | `confirmed`, `unverified` or `refuted`, with the verifier's evidence |
| `route` | `author`, `owner` or `experiment` |
| `status` | See below |
| `history` | One line per round: who did what and why |

Severity:

- **critical**: following the spec as written would cause harm, breach an owner requirement, or make a core path unbuildable.
- **high**: a contradiction, gap or unsupported mechanism that would mislead implementation or acceptance of a main path.
- **medium**: a real defect with a local consequence or an obvious safe reading.
- **low**: wording, naming or cross-reference upkeep.

Critical and high are the major findings that the stop conditions refer to.

## Status

| Status | Meaning |
|---|---|
| `open` | Confirmed or unverified, not yet handled |
| `awaiting-owner` | Put to the owner, no answer yet |
| `awaiting-experiment` | Needs an experiment that is not yet approved or finished |
| `addressed` | The author says it is fixed. The next audit has not checked it. |
| `rejected-by-author` | The author declined, with a reason. The next audit judges the reason. |
| `resolved` | A later audit confirmed the fix, or accepted the rejection |
| `rejected-by-owner` | The owner decided it is not a defect |
| `refuted` | The verifier disproved it |
| `deferred` | The owner chose to leave it, with a reason |

A finding the auditor reports as `still-open` returns to `open` and keeps its ID. A finding that reopens twice goes to the owner.

## File format

```markdown
# Spec settlement · <spec name>

Scope: <files>
Started: <date> at <git sha>
Roles: author <provider:model> · auditor <provider:model> · experimenter <provider:model or none>
Baseline: <lines> lines, <n> numbered requirements

## Summary

| ID | Round | Severity | Route | Status | Title |
|---|---|---|---|---|---|

## Rounds

### Round 1
Audit: complete | incomplete (<reason>)
New findings: <critical>/<high>/<medium>/<low> · refuted <n> · unverified <n>
Snapshot at audit: <tree id>
Growth: <lines> lines (<+/-n>), requirements <+a/-r>
Stop check: <continue | settled | cap | incomplete | growth | role failure | awaiting owner>

## Owner decisions

- <date> · <finding ID> · <decision> · <where it is recorded>

## Experiments

- <id> · <question> · approved <date> · result <one line> · evidence `experiments/<id>/`

## Findings

### F1 · <title>
<fields from the table above>
```

Record refuted findings too, with the refutation. Never delete an entry; change its status and add a history line.
