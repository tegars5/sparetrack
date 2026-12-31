# Testing and Quality Strategy — SpareTrack

## Principles

- Tests must prove observable behavior and business rules.
- Do not report tests as passed unless the command was executed and its result observed.
- Separate unit, widget, integration, database/security, and manual device checks.
- Use synthetic test data only; never place real workshop financial data or secrets in fixtures.

## Quality gates

### Every code change
- `dart format --output=none --set-exit-if-changed .`
- `flutter analyze`
- `flutter test`

Run commands from the Flutter project root. If a command is unavailable or blocked, report it explicitly.

### Unit tests
Cover pure logic such as:
- Rupiah formatting and parsing.
- Amount boundaries.
- Profit/loss calculation.
- Date period boundaries (week begins Monday).
- Transaction filtering.
- CSV sanitization.
- Validation rules.

### Widget tests
Cover:
- Loading, empty, error/retry, and populated states.
- Form validation and disabled submit while saving.
- Type change clears selected category.
- Confirmation dialogs.
- Accessibility basics, including minimum touch target where testable.
- Text scaling/layout resilience.

### Integration tests
With a disposable test backend/environment:
- Registration and email verification flow.
- Login/logout and session restoration.
- Category CRUD/activation.
- Transaction create/edit/soft-delete/undo.
- Receipt upload/retry.
- Dashboard and report consistency.
- PDF/CSV export content.

### Database and security tests
Test using at least two users/workshops:
- No cross-workshop read.
- No cross-workshop insert/update.
- No category ownership/type mismatch.
- No unauthorized hard delete.
- Storage access is workshop-scoped.
- RPCs respect RLS.
- Soft-deleted rows are excluded from financial aggregates.

## Acceptance evidence

For each feature, record:
- requirement IDs;
- test files or test cases;
- exact commands executed;
- pass/fail/blocked status;
- known gaps.

Do not use a passing Flutter analyzer as evidence that backend policies or runtime integrations are secure.
