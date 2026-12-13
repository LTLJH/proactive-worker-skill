## Reference repos (merge preparation)

These existing repositories hold features that should be mergeable into this project later:

{{REFERENCE_REPOS}}

Rules:
- Read only. Never modify, commit to, build or run anything inside a reference repo.
- Never copy real company or customer data (equipment IDs, names, figures, documents) from a reference repo. Learn features and structure only; create any needed examples as mock data.
- Keep `docs/<repo-name>-integration.md` up to date: feature list, whether this project already has an equivalent, data-model differences, merge approach (adapter / feature flag / migration), risks, priority.
- Build the merge seams test-first ahead of time: interfaces, adapter boundaries, feature flags. Track each merge item in BACKLOG.md with a score.
- Actual merging of reference-repo features needs human approval; record proposals under "Decisions for humans".
