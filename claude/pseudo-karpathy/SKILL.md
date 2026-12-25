---
name: pseudo-karpathy
description: Run or resume autonomous, budget-limited experiments against a measurable target rubric. Use for iterative hypothesis testing with small smoke checks, early rejection, and independent confirmation. Requests to design, explain, or prepare a run leave execution paused.
argument-hint: "\"<target rubric>\" \"<monetary/compute budget>\""
disable-model-invocation: true
---

# Pseudo-Karpathy

Request: $ARGUMENTS

Usage: `/pseudo-karpathy "<target rubric>" "<monetary/compute budget>"`

Accept natural language or references to project files. Examples are illustrative and grant no spending authority.

- `/pseudo-karpathy "Reach 90% classification accuracy without reducing recall" "USD 20 additional, existing project API only"`
- `/pseudo-karpathy "Reduce p95 latency below 200 ms with all correctness tests passing" "2 CPU-hours, local only, USD 0"`

## Establish the run

Start only when the user requests execution. If the target or the budget is missing, ask for it before running anything. Honor pause, stop, planning-only, and dataset restrictions. Resolve the work item, evaluation method, baseline and budget from the request and project. Reuse existing authorizations within their scope. Do not ask for routine per-trial approval when the run and spend are already authorized. A budget alone does not authorize new providers, data sharing, paid infrastructure, or unrelated changes.

Before the first experiment, record a compact run contract in the project's existing experiment tracker or a local run directory.

- Specify metric, direction, threshold, denominator, aggregation, ties, abstentions, guardrails and what counts as meaningful improvement. Freeze these before comparing variants. Keep failures and skipped examples visible. Preserve the user's rubric. If a missing detail materially changes success or spending and cannot be inferred, ask once and continue independent preparation.
- Name the baseline and record its exact configuration. Select a small, representative development smoke sample, a larger independent validation sample if feasible, and an untouched confirmation sample. Split by independent units to avoid leakage. Freeze sample IDs and seeds. Keep evaluation labels out of model inputs and hypothesis generation. If only a previously inspected sample exists, report exploratory results and do not claim independent confirmation.
- Measure or verify a comparable cached baseline on the same inputs. Establish a bounded stopping rule for diminishing returns and reserve enough budget to confirm a promising candidate. Prefer cheap offline checks and reuse unchanged outputs.

## Enforce every budget limit

Track monetary and compute limits separately in the supplied units. Honor all limits simultaneously. Distinguish additional allowance from cumulative caps. Apply any narrower project limits that still govern the run. A compute-only allowance grants no new spending. A ceiling is never a spending goal.

Use an existing metered runner or implement enforceable limits before dispatch. Maintain a durable ledger. Include setup, baseline, preflights, failed calls, retries, parallel work, judging and validation. Before each job verify in every limited dimension that

`settled + outstanding reservations + worst-case job cost + remaining confirmation reserve <= authorized cap`

When spending the confirmation reserve, count that job once. Bound tokens, runtime, workers and retries as applicable. Reserve before dispatch, atomically if concurrent, then reconcile actual usage. If usage is uncertain, retain the full reservation and reconcile before retrying. Never silently reset the ledger on resume. If a required bound cannot be enforced, skip the affected job and continue only work that fits.

Run long jobs in the background with a hard timeout, so the user can still reach you and a hung job cannot outrun the budget. Subagents you start use the user's plan or API credit: start them only when the budget allows it, and record them in the ledger.

## Iterate without supervision

1. Inspect development errors. Propose several distinct hypotheses with a mechanism, predicted metric change, falsifying observation and estimated cost. Rank by expected information or gain per unit of scarce budget.
2. Start from the best verified configuration. Isolate one meaningful change at a time in a reversible experiment. Preserve user edits and the baseline. Check correctness and invariants offline first.
3. **Smoke-test each hypothesis first.** Use matched inputs, scoring and resource settings. Never run every idea on the full set. If the smoke score fails to improve over the incumbent under the agreed rule, or any guardrail fails, log the failure, discard the change from the candidate and immediately try the next hypothesis. Do not spend on a larger evaluation of a failed idea.
4. For a promising smoke result, compare against the incumbent on fresh validation data when available. Use paired repeats for noisy results within the predeclared allowance. Promote only reproducible gains that meet the guardrails. Keep unconfirmed gains provisional. Separate evaluation failures from hypothesis failures.
5. Record each attempt before moving on. Include hypothesis, parent, change, revision or configuration, sample IDs, score and delta, guardrails, usage, remaining budget, decision and reason. Use the evidence to revise the queue. Avoid repeating failed variants without new evidence. Continue while useful and affordable without waiting for routine feedback.

## Confirm and finish

Freeze the strongest candidate before opening the untouched confirmation set. Evaluate it against the baseline under the original rubric. Use the full set only if permitted, necessary for final evaluation, and affordable after smoke and validation success. Respect any prohibition on full-set testing. Never tune on confirmation results or reuse exposed cases as fresh evidence.

Stop on confirmed success, user pause, exhausted viable hypotheses, the declared plateau rule, or insufficient resources for another justified step. A smoke result alone cannot establish the target. If confirmation misses, report the miss. Further tuning requires a fresh independent confirmation set.

Leave a reproducible best configuration, evidence and a restart point. On resume, reconcile the ledger, completed work, pending jobs, exposed samples and remaining allowance before continuing. Report baseline versus best, sample sizes, uncertainty, regressions, rejected ideas, actual and outstanding costs, remaining budget, stop reason and whether the target was independently verified.
