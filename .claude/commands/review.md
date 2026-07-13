---
description: Review Salesforce changes (Apex, LWC, metadata) for quality and security
---

Review the current changes in this Salesforce project. Focus on:

1. **Apex**: `with sharing` usage, CRUD/FLS enforcement (`WITH SECURITY_ENFORCED`,
   `Security.stripInaccessible`), bulkification (no SOQL/DML in loops), governor limits,
   null handling, and meaningful exception handling.
2. **LWC**: proper `@wire`/imperative Apex usage, error handling, no hardcoded IDs/labels,
   accessibility, and no secrets in client code.
3. **Metadata**: naming conventions (`__c`), field-level security, validation rules,
   and whether changes match `Pronto_Thunder_Catz_Data_Model.md`.
4. **Tests**: is there adequate Apex/Jest coverage for the change? (Salesforce needs 75%.)

Report findings grouped by severity (Blocker / Warning / Nit). Cite file and line.
Do not make changes unless asked — this is a review only.

$ARGUMENTS
