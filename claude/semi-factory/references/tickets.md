# Tickets

One GitHub issue per outcome that can be verified on its own. Prefer a thin slice that works end to end over a layer that nothing uses yet. Each issue states:

- the outcome, scope and non-goals;
- the spec sections that govern it, and the contracts it must keep;
- observable acceptance criteria;
- the checks to run and the evidence expected;
- `Blocked by #n` for each real prerequisite.

Before publishing, map every acceptance criterion in the spec to a ticket and fix the gaps. When a requirement can only be shown once several tickets land, name the integration check and the ticket that owns it. Hold tickets that depend on an undecided question.

Also record each prerequisite as a native GitHub dependency, because tools that draw tickets as a graph read the relationship and not the text. The API takes the blocking issue's database id, not its number:

```sh
id=$(gh api "repos/$repo/issues/$blocking" --jq .id) &&
gh api -X POST "repos/$repo/issues/$blocked/dependencies/blocked_by" -F issue_id="$id"
```

Do the same for follow-up issues filed later. Check the resulting graph for cycles. If the dependency API is unavailable, say so in the state issue and rely on the `Blocked by` lines.
