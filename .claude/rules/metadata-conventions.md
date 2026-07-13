# Metadata Conventions

Applies to `force-app/main/default/**` metadata (objects, fields, layouts, flows,
permission sets, approval processes, etc.).

## Naming

- Custom objects/fields end in `__c`; use PascalCase with underscores
  (`Driver_Payment__c`, `Payment_Status__c`). Relationship fields point from child to parent.
- Match the naming and relationships documented in `Pronto_Thunder_Catz_Data_Model.md`.
  When you add or change metadata, keep that doc in sync.

## Change discipline

- **Layer, don't overwrite.** The Pronto data model was built use-case by use-case on top
  of prior metadata. Preserve existing fields/objects when adding new ones.
- Add new fields to the appropriate permission set (`Pronto_Driver_Payments_Access`) and
  page layouts so they're actually visible/usable.
- Keep `sourceApiVersion` (currently 65.0) consistent with `sfdx-project.json`.

## Platform gotchas (from this project)

- Long Text Area fields cannot use the native `required` attribute — enforce via a
  validation rule instead.
- Queue-owner list-view filters cannot be deployed via metadata; note any required manual
  UI step.
- Field history tracking must be explicitly enabled per object/field.

## Deployment

- Validate with `--dry-run` before real deploys. Scope `--source-dir` to what changed.
- Never deploy to production without explicit confirmation.
