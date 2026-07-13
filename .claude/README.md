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

### Syncing skills (the `npx skills` CLI)

`skills-lock.json` is managed by the [Agent Skills CLI](https://agentskills.io/)
(`npx skills`) — the same standard `forcedotcom/sf-skills` uses. The lock file is the
**source of truth**; the CLI regenerates the skill folders from it (like
`package-lock.json` + `npm ci`).

```bash
# Restore skills exactly as pinned in skills-lock.json
# (new machine / fresh clone / CI) -- this is "the sync"
npx skills experimental_install

# List installed skills
npx skills list

# Update to latest upstream versions (rewrites skills-lock.json -- commit it after)
npx skills update

# Add / reinstall the full Salesforce skill set from scratch
npx skills add forcedotcom/sf-skills --all

# Install globally (user-level) so every project inherits them
npx skills add forcedotcom/sf-skills --all --global
```

**Typical flow:** skills are installed globally (`~/.claude/skills/`), so they work across
all projects without per-project syncing. Run `experimental_install` when someone clones a
repo and needs the exact pinned set; run `update` + commit `skills-lock.json` to move to
newer skills.

## Reusing this setup in new projects

Run `scripts/init-claude.ps1` from the root of a new project to scaffold this same
`.claude/` structure (see that script's header for usage).
