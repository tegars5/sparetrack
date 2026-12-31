# State and Asynchronous Work Rules

- Follow the state management decision only after it is approved.
- Model loading, success/data, empty, and error states explicitly.
- Prevent duplicate transaction submissions while saving.
- Preserve form input after recoverable network failures.
- Avoid stale async results overwriting newer screen state.
- Clear user-scoped state on logout/account change.
- Do not assume offline support; MVP requires online connectivity.
