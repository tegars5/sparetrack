# Security Rules

- Never put service-role keys, database passwords, SMTP credentials, or signing secrets in client code or Git.
- Client-side checks improve UX but do not replace database authorization.
- Do not log credentials, tokens, OTPs, signed URLs, or sensitive financial data.
- Validate inputs on the client and enforce security-critical constraints at the database boundary where specified.
- Keep receipt bucket private and use short-lived signed URLs.
- Sanitize CSV output against formula injection.
- Do not expose raw backend errors to end users.
- Review auth, RLS, storage, secret handling, and data lifecycle for security-sensitive changes.
