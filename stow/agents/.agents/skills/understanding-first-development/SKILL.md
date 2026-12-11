---
name: understanding-first-development
description: Prevent understanding debt in non-trivial AI-assisted software changes. Use when requirements or design decisions need clarification, a self-contained implementation plan needs creation or review, or the user wants to understand and approve a change before implementation. Do not impose the full workflow on routine, reversible edits or early experiments unless requested.
---

# Understanding-First Development

Optimize for two outcomes: a correct change and a product owner who can explain the goal, boundaries, and important design reasons. Treat generated code, plans, and review comments as claims to verify rather than authority.

## Workflow selection

Use the light track for a local, reversible change with clear acceptance criteria and no meaningful contract, security, privacy, or persistence risk. Inspect the relevant code, state a brief plan, implement, and run the narrowest useful verification.

Use the understanding track when the user requests it or when one or more of these conditions materially affect the work:

- requirements admit substantially different interpretations;
- the change crosses several components or introduces a public behavior;
- authentication, authorization, privacy, money, persistent data, migration, or difficult rollback is involved;
- implementation would be expensive before a design decision is settled;
- a self-contained plan must be handed to another session or agent.

For exploratory prototypes, shorten the loop to build, evaluate, record learning, and revise. Do not demand production-grade plans before the uncertainty can be resolved by an inexpensive experiment.

## Understanding track

### Evidence collection

Read repository instructions, current code, tests, issue context, and relevant primary documentation. Prefer present code and primary sources over old plans. Mark facts, inferences, and unresolved decisions separately. Find discoverable facts yourself; ask the user only for choices, intent, or unavailable business context.

### Requirement convergence

Build a decision tree from goal to dependent decisions. Ask the current frontier of material questions together, include a recommended answer and tradeoffs, then recompute after the response. Do not ask about decisions that depend on an unsettled prerequisite.

Stop when no unresolved choice could materially change scope, public behavior, architecture, data handling, risk, or acceptance criteria. Preserve explicit user choices. If the user already authorized reasonable assumptions, record those assumptions instead of reopening settled details.

### Self-contained plan

Create or review an implementation plan that a new session can execute without hidden conversational context. Follow the repository's plan convention. If none exists and a file is requested, prefer `docs/plans/YYYY-MM-DD-<slug>.md`.

When producing or reviewing a plan, read [references/deliverables.md](references/deliverables.md). Include only sections relevant to the change, but never omit acceptance criteria, verified facts, important decisions, affected areas, and verification.

Check every existing path, symbol, command, schema field, and installed dependency version named by the plan. Label new items as new. Cite primary sources for version-sensitive external APIs. Treat previous plans as historical context, not factual authority.

### Understanding brief and approval

Present a compact brief before high-impact implementation:

- one-sentence change summary;
- behavior or data flow;
- important decisions with why they exist;
- what breaks or changes if each decision is reversed;
- remaining assumptions and risks.

Use a diagram only when relationships, branches, or sequence become materially easier to understand. Do not require the user to repeat documentation mechanically. Resolve their questions and obtain confirmation of the plan, or an explicit delegation of the remaining choices, before a costly or high-impact implementation. Existing explicit authorization to execute an agreed plan counts as confirmation.

### Plan review

Review from a fresh implementation perspective. Use an independent reviewer or a fresh context when risk and available tooling justify it; model diversity is optional, not a substitute for evidence.

Triage every finding as required, worthwhile, excessive defense, or out of scope. Accept a finding only when it cites a violated requirement, repository fact, reproducible failure, or credible risk. Revise until no required finding remains. Avoid repeated review rounds without new evidence; after two unchanged rounds, report the disagreement or stopping condition instead of looping.

### Implementation handoff

Prefer a fresh session or bounded implementation agent when the approved plan is long enough to pollute implementation context. The plan is the handoff artifact, not permission to skip repository inspection. Before editing, recheck the named files and report material drift from the plan. Do not silently reinterpret an approved design decision.

### Verification and handoff

Compare the implementation with the plan and acceptance criteria. Run the narrowest meaningful type, lint, test, build, and behavior checks supported by the repository and change risk. Report actual commands and outcomes, deviations from the plan, unresolved risks, and any decision the user should retain.

## Boundaries

- Do not create issues, plans, PRs, comments, or external messages unless the user requested the artifact or the implementation workflow clearly requires it.
- Do not convert every minor edit into a gated ceremony.
- Do not hide uncertainty behind a polished plan or visual.
- Do not accept AI review findings merely because they sound cautious.
- Do not broaden authorization when handing work between sessions or agents.
