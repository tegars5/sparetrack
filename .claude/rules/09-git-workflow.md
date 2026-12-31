# Git Workflow Rules

## Baseline Git Safety Rules

- Inspect `git status` and diff before editing.
- Preserve user changes and untracked files.
- Do not run destructive commands or reset user work.
- Do not commit secrets, generated local configuration, or real user data.
- Do not push, merge, or release without explicit owner approval.
- Keep commits focused and describe only verified changes.
- Update implementation status only with evidence.

## Git Workflow — Mandatory Feature-Based Commits

### 1. Core Principle
Every completed and verified feature or implementation task MUST have its own dedicated Git commit.

Never combine unrelated features into one commit.

### 2. Required Workflow

For every task:

1. Inspect the current Git status and branch.
2. Inspect existing uncommitted changes.
3. Explain the implementation plan.
4. Obtain user approval before implementation.
5. Implement only the approved task.
6. Run relevant checks:
   - `dart format`
   - `flutter analyze`
   - Relevant unit and widget tests
7. Review `git diff` and `git diff --cached`.
8. Check for secrets, credentials, and unintended files.
9. Create one dedicated commit for the completed task.
10. Report the commit hash, files changed, tests executed, and results.

### 3. Commit Rules

- One logical feature/task = one commit.
- Use Conventional Commits.
- Commit only after successful verification.
- Never commit broken or unverified code.
- Never include unrelated changes.
- Never amend or rewrite existing commits without explicit approval.
- Never use `git reset --hard`, `git clean -fd`, or force push without explicit approval.
- Never discard user changes.

### 4. Failure Handling

If implementation or tests fail:

- Do not create a commit.
- Report the failure and its cause.
- Fix only within the approved scope.
- Re-run relevant tests.
- Ask for approval if the fix requires scope changes.

### 5. Push Policy

Local commit and remote push are separate operations.

- Creating a local commit is authorized only after the task is completed and verified.
- Pushing to GitHub requires separate explicit user approval.
- Never push automatically.

### 6. Rollback Policy

When a feature needs to be reverted:

- Inspect the affected commit and its dependent commits.
- Prefer `git revert <commit-hash>` for published commits.
- Do not rewrite shared Git history.
- Explain the consequences before executing rollback.
- Obtain user approval before rollback.

### 7. Completion Report

After every task, report:

- Task ID and feature name.
- Files changed.
- Tests and verification results.
- Commit hash and message.
- Git working tree status.
- Whether the commit has been pushed.

This workflow is mandatory for every implementation phase.
