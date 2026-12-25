# Coordination

## Ticket contract

Map the spec's acceptance criteria to the proposed tickets and check for gaps before publishing. Prefer a small end-to-end change that demonstrates useful behavior. Keep a contained change in one ticket. When several tickets must land together to demonstrate a requirement, name the integration check and the ticket responsible for it. Record unresolved decisions and hold affected tickets until those decisions are made.

Create one GitHub issue per independently verifiable outcome. Include scope, non-goals, governing spec sections, interfaces, observable criteria, required checks (including integration), evidence expected and exclusions. For every genuine prerequisite include "Blocked by #n" and create the native GitHub dependency, including on follow-ups. Check for existing edges first. With gh, obtain the blocking issue's database id and add it to the blocked issue.

```sh
id=$(gh api "repos/$repo/issues/$blocking" --jq .id) &&
gh api --method POST "repos/$repo/issues/$blocked/dependencies/blocked_by" -F issue_id="$id"
```

Verify the resulting graph. Resolve cycles and report unavailable tracker operations explicitly. Never treat an unrecorded dependency as satisfied.

## Dispatch

- Include paths to any installed Pocock guidance relevant to the worker's role in its brief. Workers can proceed with the role instructions alone if those paths are unavailable.
- Use the session model by default. Honor authorized model and effort requirements. Check available models before any explicit selection. If a required model or independent worker is unavailable, report the limitation and pause affected work. Record actual selections.
- Use the host's subagent tools (such as collaboration.spawn_agent). Start workers with fresh context where supported. Provide a self-contained brief with absolute role file path, project instructions, worktree, ticket and spec pointers, base SHA, owned scope, exclusions and checks. Provide necessary excerpts when pointers are inaccessible. Only the coordinator delegates. Give reviewers fresh context independent of the implementation conversation.
- Recompute eligible tickets after each merge. Require closed blockers and disjoint files and resources across active tickets. Default to at most three concurrent tickets, subject to available slots including reviewers. Use collaboration.list_agents to check capacity. Prioritize review and integration over starting more work.
- Agents share a filesystem. Create a dedicated branch and writable Git worktree from the verified integration SHA for each concurrent coder. Check path, branch, SHA and status before dispatch. Use explicit working directories for all operations. Never assume automatic isolation. If isolation is unavailable, serialize in a safe dedicated checkout. Preserve dirty work and remove only verified clean, unused factory worktrees after integration.
- Do independent work while agents run. Use collaboration.wait_agent when waiting, handle incoming steering, and continue within the active turn. Do not assume a later wake-up after ending the turn. Update coordinator state after every dispatch and merge and on stage or blocker changes.

## Review and integration

1. Send the actual diff, including new files, to an independent reviewer with the base, contract, exclusions and test evidence. Supply paths and revision pointers where possible.
2. Evaluate findings. Use collaboration.followup_task for an idle coder or collaboration.send_message for a running one. Recheck fixes with the reviewer. After two unresolved fix rounds, diagnose and narrow, split or revise the ticket before further dispatch.
3. Inspect the diff yourself. Stage only owned changes, commit, push the ticket branch and open a PR with "Closes #n". Verify against the current integration branch. Re-review material changes after synchronization. Run required checks on the proposed result, wait for required CI and respect branch protections.
4. Merge only on passing evidence. Verify the integrated result, record checks, SHA and review outcome on the issue and confirm closure. Reopen or track any failed acceptance condition. Recompute eligible work.
