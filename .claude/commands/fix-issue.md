---
description: Investigate and fix a bug in the Salesforce project
---

Fix the issue described below. Work methodically:

1. **Understand**: restate the problem and reproduce/trace it. For runtime errors, ask
   for or pull Apex debug logs (`sf apex get log`) and identify the root cause before editing.
2. **Locate**: find the relevant Apex classes, LWC, triggers, or metadata. Search rather
   than guess.
3. **Plan**: describe the minimal fix and any risk to existing behavior.
4. **Fix**: implement the change following `.claude/rules/`.
5. **Test**: add or update tests (Apex test class or Jest) that would have caught the bug,
   and run them.
6. **Verify**: confirm lint/format pass (`npm run lint`, `npm run prettier:verify`).

Do not change unrelated code. Explain what you changed and why.

Issue: $ARGUMENTS
