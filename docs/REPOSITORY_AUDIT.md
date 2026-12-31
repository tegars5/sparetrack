# Repository Audit — SpareTrack

> [!NOTE]
> **Superseded (2027-01-01):** This earlier audit was based only on the public GitHub repository before local workspace changes were synced. See `docs/PROJECT_AUDIT_REPORT.md` for the current, full repository and backend audit. The original content below is preserved for historical reference.

**Audit basis:** public GitHub repository `tegars5/sparetrack` on `main`, plus the uploaded `CLAUDE.md` and `PRD.md`.
**Audit limitation:** this is a read-only review of publicly visible files. It does not inspect the user's unpushed local working tree, private settings, Supabase project, secrets, or runtime behavior.

## Verified observations

| Area | Observation | Evidence / implication |
|---|---|---|
| Repository | Public repository, branch `main`, 2 commits at audit time | GitHub repository page |
| README | Still contains Flutter starter text | Replace with project-specific README |
| `pubspec.yaml` | Package name `sparetrack`; description still says `A new Flutter project.` | Update metadata when owner approves |
| Dependencies | Visible dependencies are Flutter SDK and `cupertino_icons`; dev dependencies include `flutter_test` and `flutter_lints` | No Supabase/state-management/router dependency is declared in the inspected manifest |
| `lib/main.dart` | Still contains Flutter counter demo (`MyApp`, `MyHomePage`) | No product feature implementation is visible in this file |
| `test/widget_test.dart` | Still tests counter increment | Replace/add tests as real app features are implemented |
| Product docs | Uploaded PRD defines MVP and detailed PostgreSQL/RLS SQL; uploaded CLAUDE.md references `Rules.md` | `Rules.md` was not provided for this audit; verify whether it exists locally or in another branch |

## Findings

### P0 — Documentation mismatch
The current `CLAUDE.md` is only a short pointer and references `Rules.md`, but the uploaded material available for this review did not include that file. Ensure the referenced file exists in the repository or update the pointer. This package introduces modular rules under `.claude/rules/`.

### P0 — Starter application remains
The publicly visible `lib/main.dart` and widget test are Flutter counter-template code. Do not claim SpareTrack features are implemented based on the documentation alone.

### P1 — Technical decisions are open
The PRD does not explicitly select state management, routing, dependency injection, logging/monitoring, CI/CD, or minimum Android SDK. These are recorded as Open Decisions, not silently selected by this documentation package.

### P1 — Backend is not verified
The repository manifest inspected does not declare Supabase packages, and no live Supabase project or deployed schema was inspected. Do not assume authentication, migrations, RLS, or Storage are configured.

### P1 — Test strategy needs product coverage
The visible test is a counter smoke test. It is not evidence for transaction calculations, auth, RLS isolation, report consistency, or file upload behavior.

## Recommended order

1. Review and approve this documentation baseline.
2. Resolve blocking technical Open Decisions.
3. Agree the target Flutter architecture and dependency set.
4. Configure Supabase development environment safely.
5. Implement and test database migrations/RLS before relying on client screens.
6. Build features milestone-by-milestone against PRD acceptance criteria.
7. Add CI checks and release preparation after local quality gates are stable.

## Not verified

- Local uncommitted changes.
- Current local Flutter/Dart SDK versions.
- Android application ID and minimum SDK in Gradle files.
- Supabase project settings, SMTP, Storage policies, or database state.
- Runtime behavior on a physical Android device.
- Whether `Rules.md` exists in an unpushed local copy.
