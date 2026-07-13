---
description: Run and triage Salesforce tests (Apex + LWC Jest)
---

Run the project's tests and report results.

- **LWC Jest**: `npm run test:unit` (use `npm run test:unit:coverage` when coverage is asked for).
- **Apex**: `sf apex run test --code-coverage --result-format human --target-org <alias>`
  (scope to a class with `--class-names <ClassName>` when relevant).

For any failure:
1. Show the failing test name, expected vs actual, and stack trace.
2. Identify the root cause (test bug vs product bug).
3. Propose a fix, but do not change product code to make a legitimately failing test pass
   without flagging it to me first.

Summarize pass/fail counts and coverage at the end.

$ARGUMENTS
