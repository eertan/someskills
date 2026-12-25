---
name: spec-settle-loop
description: Settle a drafted spec through bounded author and auditor rounds on different models, with a findings ledger, owner checkpoints, and optional authorized experiments.
argument-hint: "<spec file or directory> [author=<provider:model>] [auditor=<provider:model>] [experimenter=<provider:model>] [rounds=<n>] [ledger=<dir>]"
disable-model-invocation: true
---

# Settle a spec

Request: $ARGUMENTS

Use this on a written spec whose main decisions are recorded. The loop finds and repairs gaps, contradictions and unsupported mechanisms. It does not make product decisions: if the owner's intent is still open, settle that with them first. If [Matt Pocock's engineering skills](https://github.com/mattpocock/skills) are installed, `grilling` suits that, and the owner can type `grill-with-docs` or `wayfinder` for a larger design. They are optional.

Invoking this skill is the owner's request to run the loop, including the Claude subagents its roles need. It does not authorize sending the spec to another provider unless the owner or the project's instructions name that provider for a role. Experiments, commits and changes outside the spec scope need separate authorization. Follow the project's instructions.

## Roles

| Role | Does | Must not |
|---|---|---|
| Coordinator (this session) | Runs rounds, keeps the ledger, triages, asks the owner, checks stop conditions | Edit the spec, audit it, or stand in for a role that failed |
| Author | The only writer of the spec. Addresses findings by ID | Touch files outside the spec scope, commit, or record a suggestion as an owner decision |
| Auditor | Reviews the spec read-only in a fresh context each round | Edit anything, or see the author's reasoning in place of the changed text |
| Verifier | Tries to refute each new finding, in a fresh context on the auditor's model | Add findings, or reword or regrade them |
| Experimenter | Runs one approved experiment and saves its evidence | Run anything not approved, use private data, or edit the spec |

The author and auditor should be different models, so that one does not share the other's blind spots. Different providers are stronger still, when the owner allows it. Say so plainly when the configuration makes them the same.

[Role launch and briefs](ROLES.md) covers how to start each role on either provider and what each one is given. [The ledger](LEDGER.md) defines the finding schema, statuses, and file layout. Read both before round one.

## Setup

1. Resolve the spec scope to an explicit file list. Identify the project instructions and the decision records that carry owner authority.
2. Resolve role models from the arguments, then a `spec-settle-loop` section in the project instructions, then the defaults in [ROLES.md](ROLES.md). The round cap defaults to five.
3. Record the starting Git SHA, status and a [snapshot](ROLES.md#checking-what-a-role-changed). Note user-owned uncommitted edits so the loop does not attribute them to the author.
4. Create or reopen the ledger. A reopened ledger keeps its finding IDs and history.
5. Record a size baseline for the growth check: the scope's line count, plus a count of numbered requirements when the spec uses stable IDs.
6. Tell the owner the scope, roles, models, cap, and ledger path, then start. Resolve missing permissions or unavailable roles before starting.

## One round

1. **Audit.** Dispatch the auditor. From round two it first checks every finding marked addressed or rejected by the author, then reviews the whole scope again. It reports whether it completed the review.
2. **Verify.** Dispatch the verifier on the new findings. Drop refuted findings, recording why. Keep unverified findings at their original severity and route them to the owner for clarification.
3. **Triage.** Route each confirmed finding to the author, the owner, or an experiment. A finding goes to the owner when several valid fixes exist, the spec does not settle a product decision, a fix would invent a requirement, two directives contradict, or a fix would break another part of the spec. A finding needs an experiment when it turns on a fact that only running something can establish.
4. **Check the stop conditions** below before spending more.
5. **Owner checkpoint.** Put owner-routed findings to the owner in small rounds, each with the finding, the options, and a recommendation. Offer accept, choose another option, reject the finding, or discuss. Do not steer toward accepting everything. An unanswered question is not approval; that finding stays open while other work continues.
6. **Experiment**, only for an approved request. See [ROLES.md](ROLES.md#experimenter). A result is evidence for the ledger; any spec change it implies still goes through the author.
7. **Author.** Dispatch the author with the confirmed author-routed findings, the owner's decisions, and experiment results. It answers each ID as addressed or rejected with a reason.
8. **Check the author's work.** Confirm from the snapshot diff that only scope files changed. Measure growth against the baseline. Update the ledger. An addressed finding is resolved only when the next audit confirms it.

Ask the owner before applying anything that changes product behavior, authority, or scope, even when an auditor recommended it. Record such changes as owner decisions with their source, in the project's decision log if it has one.

## Stop conditions

- **Settled.** The audit completed, no critical or high finding remains unresolved (including unverified, addressed or disputed findings), and no owner question on one is pending. Remaining medium and low findings are listed, not hidden.
- **Round cap reached.** Report what is still open. Do not call the spec settled.
- **Incomplete audit.** Stop. A round the auditor could not finish never counts as a pass.
- **Meaningful growth.** If the spec grew substantially without a matching owner decision or removal, stop and ask whether to continue.
- **Role failure.** If a role's command fails, returns nothing, or changes files it must not, stop and report it. Never invent a role's output or do its work in this session.
- **Awaiting owner.** If only owner decisions or experiment approvals block progress, present the questions or requests and pause.

## Finish

Report the outcome, rounds run, models used per role, findings per round by severity, open items, owner decisions taken, experiments with evidence paths, net growth, and what was not verified. Leave the changes uncommitted unless a commit is authorized. Whether the spec is final is the owner's statement to make; do not label it so.
