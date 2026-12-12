# T-001: shared AGENTS.md and two cross-project skills

Status: done

## Why

Engineering rules are copied and drifting across feedwise, xplainn and
`~/.codex/AGENTS.md`, and only Claude Code sees `src/CLAUDE.md`. Afterwards one
file holds the rules for every project and both agents, and two skills explain
changes on demand.

## What changes

1. Engineering rules: per-project copies, `src/CLAUDE.md` and a generic Codex file → one shared `agent-kit/AGENTS.md`, loaded in every session of both agents, from any folder
   - Codex: `~/.codex/AGENTS.md` is a symlink to it. Claude Code: `~/.claude/CLAUDE.md` starts with `@~/src/agent-kit/AGENTS.md`, then five Claude-only lines.
   - It carries the workflow (task → approval → build → self-review checklist → handoff → done), the neutral "how to work with me" rules from `src/CLAUDE.md` (including: when told the budget is nearly spent, stop at a clean point and update the task), and code, test, git, security and delegation rules. No provider or model names.
   - The five Claude-only lines: Pro budget with cheapest-capable models and haiku subagents; ask before changing the session's model or effort; never Fable; Codex as second reviewer (`/codex:review`, `/codex:rescue`); `/clear` and `/compact`. The task-to-model table is dropped, and `src/CLAUDE.md` is removed.
2. Explaining a change: reading the raw diff → `explain-diff` skill
   - Given a branch, PR or commit range (default: current branch vs `main`), writes a walk-through: summary, changes in reading order with `file:line`, behavior impact, risky spots, how to verify, what is unclear.
   - Every claim points at the diff or the task file; it says "unclear" instead of guessing intent. It does not hunt for bugs.
3. Visual explanations: none → `visual-explainer` skill
   - Writes one self-contained HTML file (inline SVG/CSS/JS, no network requests) explaining a concept, code path or diff, with an optional step-through.
   - Starts from a shipped base template so pages look consistent, in light and dark.

## Decisions

| Decision | Why | Rejected |
|---|---|---|
| Workflow rules live in AGENTS.md | They apply to every change; a skill must be remembered to be called | `task-brief`/`task-review`/`handoff` skills |
| One repo, wired into both agents' user-level config | Loads everywhere, not only under `~/src`; one copy to edit; both tools read the same `SKILL.md` format | `src/CLAUDE.md`; copies per tool |
| Claude-only facts written directly in `~/.claude/CLAUDE.md` | Claude picks models well; it only lacks the budget, Fable's cost and the reviewer choice. Personal settings change with the plan, so they stay out of git | A task-to-model table; a separate `agent-kit/claude.md` |
| Project `AGENTS.md` wins on conflict | Projects know their stack (e.g. xplainn's `requirements.txt` for Docker) | Shared file as hard rules |
| Skills write local files | Works in any agent; publishing stays optional | Claude artifacts only |
| Replace `~/.codex/AGENTS.md` | It conflicts with these rules (branch names, unscoped commits, Python everywhere) | Merge both |
| `~/src/agent-kit` is its own git repo | Versioned, can get a remote later | Dotfiles |
| Python defaults are a short "when the project says nothing" section | Most projects are Python with uv; a project file overrides it | Only per project |
| Task workflow applies in repos with a `tasks/` folder | Non-code repos like `resume` stay unaffected | Everywhere |
| `visual-explainer` writes to a path you name, else `./explainers/<slug>.html`, uncommitted | Lands next to the code it explains without polluting history | A fixed global folder |

## Out of scope

- Trimming feedwise's and xplainn's `AGENTS.md` to project facts: T-002, T-003.
- `codebase-tour` and `decision-record` skills: later tasks.
- Gemini CLI, Cursor and other agents.
- A GitHub remote for agent-kit.

## Contracts & rollback

- Global agent config: `~/.codex/AGENTS.md` becomes a symlink (old file kept as `AGENTS.md.bak`); `~/.claude/CLAUDE.md` created once (none exists today) and never overwritten by later runs; `src/CLAUDE.md` moved to `src/CLAUDE.md.bak`; skill symlinks in `~/.claude/skills/` and `~/.codex/skills/`.
- Install record: `~/.agent-kit-state` lists every backup, link and created file; uninstall reverses only those.
- Rollback: `install.sh --uninstall` removes the recorded links, moves a `~/.claude/CLAUDE.md` it created aside to a timestamped name (so edits are not lost), and restores the recorded backups.

## Done when

- [x] New Claude Code and Codex sessions, one in feedwise and one in `~` (outside `~/src`), all quote the shared commit rule when asked; the Claude ones also quote the Fable rule.
- [x] Both skills are listed in Claude Code and in Codex.
- [x] `explain-diff` on feedwise's merged T-035 change gives every section, each claim with a `file:line`. *(First run: 5 line refs, many items file-only. After the review fix: 25 refs, every walkthrough item has one; files only grepped are marked so. That run's `git show` was blocked by the test's `claude -p` permissions, so it read the current files, which match the commit.)*
- [x] `visual-explainer` on one feedwise code path writes an HTML file that opens with no console errors and zero network requests.
- [x] `install.sh` run twice changes nothing the second time; `--uninstall` restores the old `~/.codex/AGENTS.md`. *(Uninstall checked in a sandbox home with copies of the real files: restored byte-identical.)*
- [x] Shared AGENTS.md has no provider or model names (`grep -iE 'claude|codex|gpt|opus|sonnet'` finds nothing).

## Plan *(for the implementer)*

1. main: write `AGENTS.md` (neutral rules from `src/CLAUDE.md` merged in) and `templates/TASK.md` (from feedwise's template, project parts removed).
2. main: write both `skills/*/SKILL.md`; `visual-explainer/assets/base.html`.
3. delegated: `install.sh` (link, back up, write `~/.claude/CLAUDE.md` only if missing, `--uninstall`, idempotent).
4. main: run install; run the checks above.

## Trial record

Pre-filled by the agent at handoff; finalized when accepted (write `unknown` rather than guessing).
- Agent / model & reviewer: main session Opus 5.5 (task, AGENTS.md, skills, review); `install.sh` by a haiku subagent; checks run as fresh `claude -p --model sonnet` and `codex exec -m gpt-6.2-sol` sessions. Independent review: Codex review (`gpt-6.2-sol`) of `main...HEAD`.
- Active time / rough cost: unknown.
- Repair rounds before acceptance: 1 (the `fix(T-001)` commit after the Codex review).
- Review findings that changed code: Codex raised 1 P1, 6 P2, 4 P3; 10 fixed. Install now records what it changes in `~/.agent-kit-state` and uninstall reverses only that (P1 foreign `CLAUDE.md`, P2 pre-existing `.bak`, P3 dangling links); missing import and recreated `src/CLAUDE.md` are refusals before any change; timestamped archives; import path follows the checkout; `CDPATH` cleared; visual-explainer check catches any remote URL; explain-diff requires line refs. Not fixed by decision: rollback after a failure partway through install (`--uninstall` recovers). 23 sandbox tests under bash 3.2 cover each scenario. The real install's record was written by hand to match what the first script did.
- Follow-ups:
  - `~/.codex/config.toml` names `gpt-6.3-astra`, which is not in Codex's model list; Codex checks and the review used `-m gpt-6.2-sol`.
  - One-shot skill runs append Claude-only suggestions (`/codex:review`, `/clear`) to their output.
  - Trim feedwise's and xplainn's `AGENTS.md` (T-002, T-003).
- First real run after merge: the install was live before merge; fresh Claude Code and Codex sessions loaded the shared rules and both skills (see Done when).
- Defects found after acceptance: none yet.
