# .claude/ — Agent Control Center

Everything the agent (Claude Code / Cursor) needs to know about this project lives here.
This folder **is committed** so the whole team shares the same instructions and guardrails.

## Layout

```
your-project/
├── CLAUDE.md               # team instructions (committed) — read every session
├── CLAUDE.local.md         # personal overrides (gitignored)
└── .claude/
    ├── settings.json       # permissions + config (committed)
    ├── settings.local.json # personal permissions (gitignored)
    ├── commands/           # custom slash commands  → /review, /deploy, /fix-issue, /test
    ├── rules/              # modular instruction files (apex-style, lwc-style, testing, metadata)
    ├── agents/             # subagent personas (code-reviewer, security-auditor)
    └── skills/             # auto-invoked Salesforce skills (gitignored bulk; see below)
```

## What's committed vs ignored

| Committed                              | Gitignored (personal / regenerable)        |
|----------------------------------------|--------------------------------------------|
| `CLAUDE.md`                            | `CLAUDE.local.md`                          |
| `.claude/settings.json`                | `.claude/settings.local.json`              |
| `.claude/commands/`, `rules/`, `agents/` | `.claude/skills/`, `.agents/`, `agent/`  |
| `skills-lock.json` (skills source of truth) | `.claude-code-history/`               |

## Salesforce skills

The full `forcedotcom/sf-skills` set is installed. To keep the repo lean and reproducible:

- **`skills-lock.json`** (repo root) is the **source of truth** — it pins every skill and
  its content hash. This file **is committed**.
- The actual skill folders (`.claude/skills/`, `.agents/skills/`, `agent/skills/`) are
  **gitignored** — they're regenerated from the lock file, and are also available globally
  in `~/.claude/skills/` so they work across all your projects automatically.

### Sync skills into a project

Skills already resolve globally from `~/.claude/skills/`. To materialize/refresh the
project-local copies from the lock file, use the Salesforce skills tooling that manages
`skills-lock.json` (the same tool that created it). Committing `skills-lock.json` lets any
teammate reproduce the exact same skill set.

## Reusing this setup in new projects

Run `scripts/init-claude.ps1` from the root of a new project to scaffold this same
`.claude/` structure (see that script's header for usage).
