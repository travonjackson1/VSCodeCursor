---
description: Safely deploy Salesforce metadata to an org
---

Deploy Salesforce source to an org. Follow these steps carefully — deploys affect live orgs.

1. Confirm the **target org alias** with me before running anything. If none is given,
   list orgs with `sf org list` and ask which to use.
2. Show me exactly what will be deployed. Prefer a scoped `--source-dir` over the whole
   project when the change is localized.
3. **Run a validation-only dry run first**:
   `sf project deploy start --source-dir <dir> --target-org <alias> --dry-run`
4. Summarize the dry-run results (component successes/failures, test results).
5. Only after I approve, run the real deploy (without `--dry-run`).
6. If tests are required, run them and report coverage.

Never deploy to a production org without explicit confirmation.

$ARGUMENTS
