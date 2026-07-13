# CLAUDE.md — Project Instructions

Read this at the start of every session. It defines how to work in this repo.
Detailed conventions live in `.claude/rules/`; reusable prompts in `.claude/commands/`.

## What this project is

A **Salesforce DX** project containing two demos built on the same org metadata:

1. **Pronto Thunder Catz** — a B2B food-delivery CRM data model (driver payments,
   fraud detection, delivery orders, RAG knowledge base). Full spec:
   `Pronto_Thunder_Catz_Data_Model.md`.
2. **Pepsi Field Service** — Route Service Log tracking + Escalation Wizard LWCs.
   See `README.md`.

All source lives under `force-app/main/default/`. Target org alias for Pronto work
is `pronto-demo-org`.

## Tech stack

- Salesforce Platform: Apex, Lightning Web Components (LWC), SOQL, metadata (objects,
  fields, flexipages, flows, permission sets, approval processes).
- API version: **65.0** (see `sfdx-project.json`).
- Tooling: Salesforce CLI (`sf`), `sfdx-lwc-jest`, ESLint, Prettier, Husky, lint-staged.

## Key commands

```bash
# Deploy source to an org
sf project deploy start --source-dir force-app --target-org <alias>

# Retrieve metadata
sf project retrieve start --source-dir force-app --target-org <alias>

# Run all LWC Jest unit tests
npm run test:unit

# Run a specific Apex test class with coverage
sf apex run test --class-names <ClassName> --code-coverage --result-format human --target-org <alias>

# Lint + format
npm run lint
npm run prettier

# List / switch orgs
sf org list
```

## Working agreements

- **Never deploy or delete metadata in an org without explicit confirmation.** Deploys
  affect live orgs. Default to `--dry-run` / validation when unsure.
- Prefer editing existing metadata over recreating it. Each Pronto use case was layered
  on top of the previous one — do not overwrite prior metadata.
- When adding a custom field/object, follow the naming and structure in
  `.claude/rules/metadata-conventions.md`.
- Apex must have test coverage (Salesforce requires 75% org-wide). Write tests for new
  Apex — see `.claude/rules/testing.md`.
- Respect field-level security and CRUD in Apex (`WITH SECURITY_ENFORCED`, `Security.stripInaccessible`,
  `with sharing`). Security details in `.claude/rules/apex-style.md`.
- LWC conventions (naming, `@wire`, error handling, accessibility) in
  `.claude/rules/lwc-style.md`.

## Guardrails

- Do not commit secrets, org credentials, or `.env` files.
- The `taylormade-analytics/` folder is a separate project tracked in its own repo — do
  not modify it here.
- Salesforce skills (Agentforce, Apex, LWC, Data Cloud, DevOps, etc.) are installed and
  auto-invoked. See `.claude/README.md` for how skills are synced.

## Salesforce skills available

This repo has the full `forcedotcom/sf-skills` set installed (see `skills-lock.json`).
Let the agent auto-invoke the right skill for a task (e.g. generating Apex, LWC,
custom objects, running tests, deploying metadata, Data Cloud, Agentforce). Do not
hand-roll a workflow when a skill exists for it.
