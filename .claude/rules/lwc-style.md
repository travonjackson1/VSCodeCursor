# Lightning Web Component Conventions

Applies to `force-app/main/default/lwc/**`.

## Structure & naming

- Component folder + files use camelCase (`escalationWizard`). Public properties use
  `@api`; reactive private state uses `@track` only when needed (objects/arrays).
- Keep templates declarative; move logic into the `.js` controller.
- Externalize user-facing text to custom labels where the project uses them; avoid
  hardcoded strings and never hardcode record/org IDs.

## Data access

- Prefer `@wire` to Apex or UI API for reactive reads; use imperative Apex for actions.
- Handle both the `data` and `error` branches of every wire/imperative call. Surface
  errors to the user (e.g. toast) and never leave the UI in a silent broken state.
- Do not put secrets or privileged logic in client-side code — it is fully visible.

## Quality

- Accessibility: label form inputs, support keyboard nav, use semantic markup / SLDS.
- No `console.log` left in committed code.
- Lint clean (`npm run lint`) and formatted (`npm run prettier`).

## Testing

- Add Jest tests under `__tests__/`. Mock Apex and wire adapters. Run with
  `npm run test:unit`. See `testing.md`.
