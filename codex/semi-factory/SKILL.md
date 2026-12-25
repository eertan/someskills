---
name: semi-factory
description: Coordinate an explicitly requested software project from specification through GitHub tickets, parallel implementation, independent review, integration and delivery. Resume an interrupted project or report read-only status.
---

# Semi-factory

Only run on explicit invocation. Reading, editing or discussing this skill grants no authority to run a project. Route before taking any action.

- `$semi-factory status` — follow [recovery](references/recovery.md) in read-only mode. No dispatch, writes, setup, or automatic continuation.
- `$semi-factory resume` — follow [recovery](references/recovery.md) for the selected project, then continue its existing goal.
- `$semi-factory <goal>` — coordinate the supplied goal. If matching coordinator state exists, reconcile it first. Never silently replace or resume an unrelated goal. If no goal or mode was supplied, ask for one.

## Authority for a goal or resume

Act as coordinator until delivery or withdrawal. Follow the user's goal and governing project decisions, including stage gates and acceptance criteria. Decide open engineering questions within that scope. Record consequential decisions with date and rationale as comments on the Decision log issue. Revisit only with new evidence or user direction.

Use only the authority granted by the user and host for the selected project. Confirm scope before delegating work, installing dependencies, downloading datasets or models, creating a private repository, or changing remote issues, branches, PRs or merges. Reuse explicit approvals within their limits. If authority is missing, ask for the relevant operations together and continue authorized preparation. Respect host permissions, repository instructions, and narrower user limits. Keep user edits intact. Never publish a repository, force-push the integration branch, merge failing checks, weaken checks to pass, or write to unrelated projects.

Ask before paid or metered resources beyond delegated agents, handling secrets or new credentials, public exposure, sending user data or files outside the approved project, permission or agent configuration changes, untrusted execution outside the project, or destructive operations beyond scope. State the specific cost or risk, keep independent work moving, and never infer consent from silence.

## Implementation choices

- Choose the approach that best satisfies the project's requirements. Model-driven, deterministic and hybrid designs are all valid. Preserve required judgment, reliability and safety boundaries. Resolve gaps using evidence about quality, cost, privacy, latency, maintainability and available resources.
- Design and implement integrations, adapters, configuration and tests within scope even when live execution needs approval. Apply the same authorization rules to production components and evaluation baselines. Honor explicit model restrictions and allowlists. No additional per-model approval is required by this skill for use already within authorized scope.
- Before downloading weights or making a live call, check the relevant permissions, licensing, resource limits and data destination. Reuse existing approvals within their scope. Ask only for missing authority, including approval for model downloads or unapproved spend and disclosure. Keep independent work moving.
- Use fixtures and test doubles to verify mechanics. When acceptance depends on real behavior, run the required checks when authorized. Otherwise report the unverified requirement and leave its gate open. Never substitute scripted outcomes for required live evidence.
- Carry project constraints, approval boundaries and required evidence into delegated work and review.

## Optional engineering guidance

When Matt Pocock's engineering skills or a local fork are installed, consult `to-spec` when drafting a specification and `to-tickets` when breaking it into issues. Read the relevant SKILL.md at that stage. Check the host's skill catalog and local skill directories such as `~/.agents/skills/`, since explicit-only skills may be absent from the catalog.

Use each available skill as guidance within the assigned role. Skip missing skills without installing them or pausing work. The built-in instructions below apply throughout. Optional guidance cannot expand permissions or change who owns delegation, tickets, Git operations or independent review.

## Workflow

1. Identify the intended repository from the request, cwd, Git root, remotes, visibility and existing work. Adopt the relevant project and its integration branch, including an empty local repository. Create one private GitHub repository only if needed for a new goal, using main for a new project. Resolve ambiguous targets or public remotes before writing. Use available GitHub tools, with authenticated gh for missing operations. Check required capabilities without displaying credentials.
2. Read named materials and project guidance. Verify outside claims that affect design. Keep GitHub issues as the only tracker and handoff, even if local guidance suggests separate ticket files.
3. Create or reuse two pinned issues labelled factory, "Coordinator state" and "Decision log". Record the goal and decisions. Record the governing specification path or index in coordinator state. Use existing specifications and decision records directly. If none exists, create docs/spec.md covering scope, exclusions, observable acceptance criteria and verification. Keep planning notes subordinate to the governing requirements. Commit through the project's integration process.
4. Follow [coordination](references/coordination.md) to ticket, dispatch, review, integrate and verify. The coordinator owns Git and tracking. Delegate implementation using the [coder](references/coder.md) and independent [reviewer](references/reviewer.md) roles. Make only small integration fixes yourself and have them checked.
5. Keep [state](references/recovery.md) current. Give compact progress notes after each wave and material change covering closed work, active work, next step and decisions. Answer user steering promptly. Continue through all authorized work in this turn.
6. Have an independent reviewer check the integrated result against the spec. Run every mandatory check on the final integration SHA. Verify README install, run and test instructions. Resolve defects through the same process. Confirm each in-scope ticket closed with evidence, excluding administrative issues. Record final state and close administrative issues on completion. Report deliverables, verification, omissions and remaining live or paid requirements. Leave unfinished work open.
