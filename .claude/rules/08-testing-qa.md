# Testing and QA Rules

- Read `docs/TESTING.md` and feature acceptance criteria before implementation.
- Add tests for changed business behavior.
- Run formatter, analyzer, and relevant tests.
- Test date boundaries, amount limits, soft delete, and report consistency.
- Database/RLS claims require tests against a configured backend, not mocks alone.
- Report exact commands and outcomes.
- Mark unrun checks as unverified; never fabricate success.
