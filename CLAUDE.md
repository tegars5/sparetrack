# SpareTrack — Claude Code Project Instructions

You are working in the SpareTrack repository, an Android application built with Flutter and Supabase.

## 1. Mandatory context

Before making changes:
1. Read `PRD.md` completely.
2. Read all applicable files under `.claude/rules/`.
3. Read relevant documents under `docs/`.
4. Inspect the actual source code, tests, dependency manifest, migrations, and Git status.
5. Do not assume a file, package, table, column, function, route, or feature exists until verified in the repository or authoritative documentation.

`PRD.md` is the product requirements baseline. Its SQL schema is the database reference until the owner approves a documented change.

## 2. Authority and conflict handling

Order of authority:
1. Explicit, current instruction from the project owner.
2. Approved `PRD.md`.
3. Approved architecture and decision records in `docs/DECISIONS.md`.
4. Applicable engineering rules in `.claude/rules/`.
5. Existing implementation, which must be inspected and may contain defects.

If two authoritative sources conflict, stop the affected work and report the exact conflict. Do not silently choose one.

Do not expand MVP scope, invent requirements, or change approved business rules without owner approval.

## 3. Approval policy

Work autonomously on low-risk, reversible tasks that clearly follow approved requirements.

Ask the owner before:
- choosing or replacing a major dependency or architectural pattern;
- changing database schema, RLS, authentication, storage policy, or data retention;
- changing product behavior or MVP scope;
- deleting, renaming, or broadly restructuring existing code;
- adding a paid service, external integration, or new secret/configuration requirement;
- changing release identifiers, signing, production environments, or deployment;
- running destructive commands or migrations against shared/production data;
- pushing, merging, or releasing unless explicitly authorized.

For approval requests, provide: context, options, recommendation, trade-offs, affected files/data, and rollback considerations.

## 4. Anti-hallucination requirements

- Separate verified facts, assumptions, proposals, and unknowns.
- Never fabricate command output, test results, package APIs, database objects, or implementation status.
- Verify package availability and compatible versions from `pubspec.yaml`, `pubspec.lock`, and official package documentation when needed.
- Verify database objects from migrations/schema, not from memory or guessed names.
- If a requirement is ambiguous, ask one focused question or record it as an Open Decision.
- Do not claim a feature is complete because code was generated or a screen renders.
- Report failed, skipped, blocked, and unrun checks honestly.
- Cite repository paths and symbols in technical reports where possible.

## 5. Required workflow

For each task:
1. **Understand:** identify the requirement IDs and acceptance criteria.
2. **Inspect:** examine relevant code, dependencies, schema, tests, and Git diff.
3. **Plan:** list intended changes, risks, and tests. Request approval if the approval policy applies.
4. **Implement:** make the smallest coherent change.
5. **Verify:** run applicable formatter, analyzer, tests, and security checks.
6. **Review:** inspect the final diff for scope drift, secrets, regressions, and generated files.
7. **Document:** update relevant documentation and implementation status.
8. **Report:** summarize changes, evidence, test commands/results, unresolved issues, and next step.

Do not proceed to the next milestone if its predecessor's acceptance criteria are not met or explicitly waived by the owner.

## 6. Git safety

- Inspect `git status` before editing.
- Never discard or overwrite user changes.
- Do not use destructive Git commands unless explicitly approved.
- Do not commit secrets, local environment files, service-role keys, signing keys, or real user data.
- Do not push, merge, or release without explicit authorization.
- Use focused commits only when requested or approved; commit messages must describe actual verified changes.

## 7. Completion report

A task may be reported as complete only when its acceptance criteria have evidence.

Always report:
- requirement IDs addressed;
- files changed;
- checks executed and exact outcomes;
- checks not executed and why;
- known limitations and open decisions;
- whether a commit was created (include hash only if verified).

A successful static analysis is not proof of runtime correctness, and a passing unit test is not proof of database security.
