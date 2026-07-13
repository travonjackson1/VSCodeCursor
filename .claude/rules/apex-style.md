# Apex Conventions

Applies to `force-app/main/default/classes/**/*.cls` and triggers.

## Security (non-negotiable)

- Declare sharing explicitly: `public with sharing class ...` unless there is a documented
  reason for `without sharing`.
- Enforce CRUD/FLS: use `WITH SECURITY_ENFORCED` in SOQL, or `Security.stripInaccessible`
  for DML, or explicit `Schema.sObjectType.<Obj>.isAccessible()/isUpdateable()` checks.
- Never expose data the running user cannot see through `@AuraEnabled` methods.
- Never hardcode record IDs, org IDs, or secrets.

## Bulkification & governor limits

- No SOQL, SOSL, or DML **inside loops**. Query/collect first, operate on collections.
- Use maps/sets for lookups instead of nested loops.
- Assume triggers process up to 200 records per invocation.

## Structure & readability

- One trigger per object; keep logic in a handler class, not the trigger body.
- Methods do one thing; keep them small. Name methods and variables descriptively.
- Catch specific exceptions; never swallow errors silently. Add context to rethrown errors.
- Use `@AuraEnabled(cacheable=true)` for read-only methods called from LWC where possible.

## Testing

- Every new/changed class needs a test class (`*Test.cls`) — see `testing.md`.
- Use `@TestSetup`, `Test.startTest()/stopTest()`, and assert on real outcomes (not just
  "no exception"). Do not use `SeeAllData=true`.
