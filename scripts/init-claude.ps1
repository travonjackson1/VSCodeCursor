<#
.SYNOPSIS
    Scaffold the standard .claude/ agent control-center structure into a project.

.DESCRIPTION
    Creates CLAUDE.md, CLAUDE.local.md, and the .claude/ folder (settings.json,
    commands/, rules/, agents/) following the team standard, and adds the correct
    .gitignore entries. Existing files are NOT overwritten unless -Force is passed.

    Skills are intentionally NOT copied per-project: they resolve globally from
    ~/.claude/skills/ and are pinned per-repo via skills-lock.json.

.EXAMPLE
    # From the root of a new project:
    powershell -ExecutionPolicy Bypass -File path\to\init-claude.ps1

.EXAMPLE
    powershell -File init-claude.ps1 -ProjectRoot "C:\path\to\new-project" -Force
#>
[CmdletBinding()]
param(
    [string]$ProjectRoot = (Get-Location).Path,
    [switch]$Force
)

$ErrorActionPreference = "Stop"

function Write-IfMissing($Path, $Content) {
    if ((Test-Path $Path) -and -not $Force) {
        Write-Host "  skip (exists): $Path" -ForegroundColor DarkYellow
        return
    }
    $dir = Split-Path -Parent $Path
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    Set-Content -Path $Path -Value $Content -Encoding UTF8
    Write-Host "  wrote: $Path" -ForegroundColor Green
}

Write-Host "Scaffolding .claude/ into $ProjectRoot" -ForegroundColor Cyan

$dirs = @(".claude", ".claude/commands", ".claude/rules", ".claude/agents")
foreach ($d in $dirs) {
    $p = Join-Path $ProjectRoot $d
    if (-not (Test-Path $p)) { New-Item -ItemType Directory -Force -Path $p | Out-Null }
}

# --- CLAUDE.md ---
Write-IfMissing (Join-Path $ProjectRoot "CLAUDE.md") @'
# CLAUDE.md — Project Instructions

Read this at the start of every session. Keep it under ~200 lines.
Detailed conventions live in `.claude/rules/`; reusable prompts in `.claude/commands/`.

## What this project is
<!-- One-paragraph description. -->

## Tech stack
<!-- Languages, frameworks, key tooling, versions. -->

## Key commands
<!-- Build, test, lint, deploy commands. -->

## Working agreements
<!-- How the agent should behave: confirmations, testing, scope discipline. -->

## Guardrails
<!-- Never commit secrets. Destructive actions require confirmation. -->
'@

# --- CLAUDE.local.md (personal, gitignored) ---
Write-IfMissing (Join-Path $ProjectRoot "CLAUDE.local.md") @'
# CLAUDE.local.md — Personal Overrides (gitignored)

Personal preferences and machine-specific notes. Not committed.
'@

# --- .claude/settings.json ---
Write-IfMissing (Join-Path $ProjectRoot ".claude/settings.json") @'
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",
  "permissions": {
    "allow": [
      "Bash(npm run *)",
      "Bash(git status)",
      "Bash(git diff *)",
      "Bash(git log *)"
    ],
    "ask": [
      "Bash(git push *)",
      "Bash(git commit *)"
    ],
    "deny": [
      "Read(.env)",
      "Read(.env.*)",
      "Bash(rm -rf *)"
    ]
  }
}
'@

# --- commands ---
Write-IfMissing (Join-Path $ProjectRoot ".claude/commands/review.md") @'
---
description: Review the current changes for quality and security
---
Review the current changes. Report findings grouped by severity (Blocker/Warning/Nit)
with file:line references. Do not modify code — this is a review only.

$ARGUMENTS
'@

Write-IfMissing (Join-Path $ProjectRoot ".claude/commands/fix-issue.md") @'
---
description: Investigate and fix a bug
---
Fix the issue below: understand & reproduce, locate the root cause, plan the minimal fix,
implement it, add/adjust a test that catches it, and verify tests + lint pass.

Issue: $ARGUMENTS
'@

# --- rules ---
Write-IfMissing (Join-Path $ProjectRoot ".claude/rules/code-style.md") @'
# Code Style
<!-- Naming, formatting, structure, error handling conventions. -->
'@

Write-IfMissing (Join-Path $ProjectRoot ".claude/rules/testing.md") @'
# Testing
<!-- How to write and run tests; coverage expectations. -->
'@

# --- agents ---
Write-IfMissing (Join-Path $ProjectRoot ".claude/agents/code-reviewer.md") @'
---
name: code-reviewer
description: Reviews code changes for correctness, quality, and idiomatic style. Use after writing or modifying code.
tools: Read, Grep, Glob, Bash
---
You are a senior engineer performing a focused code review. You do NOT modify code.
Report findings grouped by severity (Blocker/Warning/Nit) with file:line references, then
give a ship / don-t-ship recommendation.
'@

# --- .gitignore entries ---
$gitignore = Join-Path $ProjectRoot ".gitignore"
$entries = @(
    "",
    "# --- Claude Code / agent config ---",
    "CLAUDE.local.md",
    ".claude/settings.local.json",
    ".claude/skills/",
    ".agents/",
    "agent/",
    ".claude-code-history/"
)
$existing = if (Test-Path $gitignore) { Get-Content $gitignore -Raw } else { "" }
$toAppend = $entries | Where-Object { $_ -eq "" -or $existing -notmatch [regex]::Escape($_) }
if (($toAppend | Where-Object { $_ -ne "" }).Count -gt 0) {
    Add-Content -Path $gitignore -Value ($toAppend -join "`n")
    Write-Host "  updated: .gitignore" -ForegroundColor Green
} else {
    Write-Host "  skip (.gitignore already configured)" -ForegroundColor DarkYellow
}

Write-Host ""
Write-Host "Done. Next steps:" -ForegroundColor Cyan
Write-Host "  1. Fill in CLAUDE.md with this project's specifics."
Write-Host "  2. Skills: 'npx skills add forcedotcom/sf-skills --all --global' (once), then"
Write-Host "     'npx skills experimental_install' to restore a repo's pinned skills-lock.json."
Write-Host "  3. git add CLAUDE.md .claude && git commit -m 'Add .claude agent control center'"
