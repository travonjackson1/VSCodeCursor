# Testing Conventions

## Apex

- Salesforce requires **75% org-wide coverage** to deploy; aim higher on new code and
  cover meaningful branches, not just lines.
- Structure: create data in `@TestSetup`; wrap the code under test in
  `Test.startTest()` / `Test.stopTest()`; assert on concrete results with messages.
- Test positive paths, negative paths (validation rules, permission errors), and bulk
  (200 records) scenarios.
- Never use `@IsTest(SeeAllData=true)`. Create your own test data.
- Run: `sf apex run test --class-names <ClassName> --code-coverage --result-format human --target-org <alias>`

## LWC (Jest)

- Tests live in `__tests__/` next to the component.
- Mock `@salesforce/apex/...` and wire adapters; assert on rendered DOM and emitted events.
- Clean up the DOM between tests. Run: `npm run test:unit` (or `:coverage`).

## Before finishing any change

- Run the relevant tests and lint/format checks. Do not weaken or delete a test to make
  a suite pass — flag failing tests instead.
