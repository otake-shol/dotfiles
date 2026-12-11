# Deliverable patterns

Use these patterns when the task needs the corresponding artifact. Adapt headings to repository conventions and omit irrelevant optional sections.

## Implementation plan

### Context

- Problem and user outcome
- Current behavior
- Scope and non-goals
- Constraints and explicit assumptions

### Acceptance criteria

Write observable outcomes. Separate automated checks from manual behavior checks.

### Verified facts

Record each fact with its evidence: current file or symbol, command output, issue statement, or primary documentation URL. Label inferences and facts that still require confirmation.

### Design decisions

Give consequential decisions stable identifiers such as `D-01`.

For each decision record:

- choice;
- reason;
- rejected or deferred alternatives;
- consequence if reversed or violated.

Do not create decision records for ordinary implementation details.

### Change map

List affected components and files with the intended change. Mark new paths explicitly. Explain important control flow, data flow, state transitions, or ownership boundaries.

### Verification matrix

Map each acceptance criterion and major failure mode to a test level, test location, command, and expected result. Include manual steps only for behavior that automation does not cover economically.

### Delivery risk

Include compatibility, rollout, rollback, observability, privacy, security, and migration details only when applicable. Identify unresolved decisions and the person or evidence needed to close them.

## Understanding brief

Keep the brief smaller than the plan:

1. One-sentence summary
2. System or behavior flow
3. Decision cards for consequential choices
4. Failure or tradeoff if a decision changes
5. Open questions and owner confirmation

Prefer rearranging verified plan facts over inventing a second explanation that can drift.

## Review record

For each accepted or rejected review finding record:

- finding and evidence;
- classification: required, worthwhile, excessive defense, or out of scope;
- disposition and plan change;
- unresolved disagreement, if any.

Stop when no required finding remains, acceptance criteria remain covered, and further rounds repeat earlier opinions without new evidence.

## Implementation handoff

Summarize:

- approved plan path or source;
- decisions that must not be silently changed;
- verification commands and expected results;
- known assumptions and risks;
- actual deviations and final verification results after implementation.
