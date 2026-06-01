# Pepsi — Agentforce Vibes Rules (EXAMPLE / DEMO ONLY)

> **This is a demonstration example only.** It is intentionally named so that
> Agentforce will **not** auto-load it. Agentforce only loads a `.a4drules`
> file, a `.a4drules/` folder, or an `agents.md` file. To make these rules
> active in a project, copy this content into one of those locations
> (for example, `.a4drules/10-apex.md`).
>
> Rules persistently shape how Agentforce generates code so that output stays
> inside the guardrails approved by the **Enterprise Architecture (EA) team**
> and the **AI Council**. They travel with the repo, so every developer and
> every Agentforce session inherits the same standards.

---

## How Pepsi uses these rules

| Governance body | Responsibility | How rules help |
| --- | --- | --- |
| Enterprise Architecture (EA) team | Approves solution architecture and patterns | Encodes approved patterns (service layer, naming, integration boundaries) so generated code conforms by default |
| AI Council | Approves agents and AI usage | Encodes data-handling, PII, and review requirements so Agentforce output is compliant before human review |
| Delivery teams | Build features | Develop inside the approved guardrails without re-reading every standard |

Recommended layout for an active ruleset (numeric prefixes control load order):

```
.a4drules/
├── 00-global.md
├── 10-apex.md
├── 20-lwc.md
├── 30-security-compliance.md
└── 40-testing.md
```

---

## 00 — Global rules (all files)

- Follow architecture patterns approved by the EA team. Do not introduce a new
  integration pattern, framework, or third-party library without an approved
  architecture decision record (ADR) referenced in the pull request.
- Prefer clarity over cleverness. Generated code must be readable by a developer
  unfamiliar with the feature.
- Never hardcode org-specific IDs, usernames, endpoints, or secrets. Use Custom
  Metadata, Custom Settings, or Named Credentials.
- Every change must be deployable via `sf project deploy start` and must not
  depend on manual setup steps that are not captured in metadata.
- Add a brief comment only when intent is non-obvious. Do not narrate code.

## 10 — Apex rules
**Applies to:** `**/*.cls`, `**/*.trigger`

- Use `with sharing` (or `inherited sharing` where appropriate) on all classes
  that execute in user context. Justify any `without sharing` in a comment.
- One trigger per object. Triggers contain no business logic — delegate to a
  handler class (e.g., `AccountTriggerHandler`).
- Bulkify everything. No SOQL, SOSL, or DML inside `for` loops. Queries and DML
  operate on collections.
- Respect governor limits: query only the fields you use, filter with selective
  `WHERE` clauses, and avoid unbounded queries.
- Enforce CRUD/FLS for user-context operations (`WITH USER_MODE`,
  `Security.stripInaccessible`, or explicit checks).
- Catch exceptions meaningfully; for Lightning controllers, throw
  `AuraHandledException` with a user-safe message. Never swallow exceptions.
- Naming: classes `PascalCase`, methods/variables `camelCase`, constants
  `UPPER_SNAKE_CASE`. Controllers end in `Controller`, handlers in `Handler`,
  test classes in `Test`.
- `@AuraEnabled(cacheable=true)` for read-only methods that back LWC wires.

## 20 — Lightning Web Component rules
**Applies to:** `**/lwc/**/*.js`, `**/lwc/**/*.html`

- Components must be mobile-responsive and accessible (labels on inputs, keyboard
  navigation, sufficient contrast). Use SLDS utility classes before custom CSS.
- No business logic in the template. Keep logic in the `.js`; templates render.
- Get data through `@wire` to Apex or `uiRecordApi`. Avoid imperative Apex calls
  unless an action is user-initiated.
- Handle the three data states explicitly: loading, empty, and error.
- Never expose stack traces or raw error objects to users — show a friendly
  message and log details for diagnostics.
- Expose components for App Builder with a clear `masterLabel` and `description`,
  and scope `targets`/`objects` to the intended pages only.

## 30 — Security & compliance (AI Council)
**Applies to:** all files

- Do not log, store, or transmit PII or customer data outside approved systems.
  No PII in debug logs, comments, test data, or sample records.
- All inbound/outbound integrations use Named Credentials and approved endpoints
  only. No raw credentials in code or metadata.
- Any agent, prompt template, or AI-backed feature requires AI Council sign-off
  referenced in the PR description before merge.
- Generated test data must be synthetic and clearly fictitious.
- Flag (do not auto-resolve) anything that touches authentication, sharing rules,
  or data export for explicit human review.

## 40 — Testing & quality
**Applies to:** `**/*.cls`

- Every Apex class ships with a dedicated test class achieving ≥ 85% coverage of
  the class under test (not just org-wide minimum).
- Tests assert behavior and outcomes — not just code execution. Include positive,
  negative, bulk (200+ records), and permission/`runAs` scenarios.
- Use `@testSetup` for shared data; never rely on existing org data (`SeeAllData`
  is prohibited).
- A change is not "done" until tests pass locally and the deploy validates.
```
sf apex run test --code-coverage --result-format human --target-org <alias>
```
