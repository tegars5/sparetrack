# Error Handling Rules

- Map technical failures to clear Indonesian user messages.
- Preserve useful diagnostic context in safe developer logs without secrets or sensitive payloads.
- Provide retry only when retry is safe.
- For uncertain transaction-save outcomes, follow PRD: preserve form data and ask the user to check the transaction list before retrying.
- Receipt upload failure must not undo a transaction that has already been saved.
- Do not swallow exceptions silently.
