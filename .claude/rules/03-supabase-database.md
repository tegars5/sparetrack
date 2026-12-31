# Supabase and Database Rules

- Treat SQL in `PRD.md` as the schema baseline.
- Verify table/column/function names from migrations or schema before writing queries.
- Use migrations for every schema change; never silently edit an applied migration.
- Never trust client-supplied `workshop_id`.
- RLS is mandatory for workshop-owned data.
- Do not disable RLS to make a feature work.
- Test with two separate workshop owners.
- Keep report functions consistent with the approved `SECURITY INVOKER` and RLS design.
- Ask approval before changing schema, policies, triggers, grants, RPCs, or storage rules.
