# Dart and Flutter Rules

- Follow effective Dart style and repository analyzer configuration.
- Run `dart format` and `flutter analyze` on changed code.
- Prefer small, focused widgets and immutable configuration where appropriate.
- Avoid business calculations inside widget build methods.
- Dispose controllers, focus nodes, and subscriptions when their lifecycle ends.
- Handle asynchronous lifecycle safely; do not update disposed widgets.
- Use semantic labels and accessible touch targets.
- Do not add dependencies without checking compatibility and obtaining approval for major architectural dependencies.
