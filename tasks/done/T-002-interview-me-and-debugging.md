# T-002: interview-me skill and a debugging section

Status: done

## Why

Vague requests get turned into tasks built on guesses I never stated, and
nothing in AGENTS.md says what to do when something breaks. Afterwards a
vague request starts with a short interview that keeps my own thinking in
front, gives me context to decide, and ends in an explicit yes; failures
follow one debugging routine.

## What changes

1. Shaping a request: drafting a task straight from a vague ask → `interview-me` skill ("answer first, then compare")
   - Opens with what is still open (who, why now, success, constraint), not a guess. Opinion questions come one at a time, in plain text, with context instead of candidate answers: what was found (with sources), what the answer affects, and optional neutral things to weigh.
   - The agent's own read comes only after my answer ("I'd have guessed X because…"), or when I ask. Choices between real alternatives, once I have a view, may use option cards: each with its tradeoff, no "(Recommended)", no preference order, free text always open.
   - Ends with a restatement in my words (Outcome / Who / Why now / Success / Constraint / Out of scope) and an explicit yes ("whatever you think" is not one); then it drafts the task (in repos with `tasks/`) and stops for approval. It does not run for clear or mechanical requests, or when no person will reply.
2. Debugging: no rule → a "When something breaks" section in the shared AGENTS.md (about 6 lines)
   - Stop adding changes and keep the evidence; reproduce first, with a failing test where possible; narrow down where it fails; fix the cause, not the symptom; keep the test as a regression guard.
   - After two failed fix attempts, stop, say what was tried, and suggest a second opinion from a different model.
3. Task rule: AGENTS.md's Tasks section says to interview first when a request lacks who, why, success or the binding constraint.

## Decisions

| Decision | Why | Rejected |
|---|---|---|
| Interview as a skill, debugging as rules | Interviewing is a procedure for some requests; debugging applies whenever anything fails | Upstream's 300-line debugging skill |
| Adapt `interview-me` in our own words, with a credit line | Keeps it short and in our style; MIT allows it | Copying the upstream file |
| Interview ends in a task draft, not code | Matches the existing approve-before-build flow | Upstream's hand-off to spec and planning skills |
| Context, not candidates, while I'm forming an opinion; the agent's read after my answer | Keeps my own thinking instead of anchoring me on a guess; the contrast still sharpens it | Upstream's guess attached to every question; recommended-first option cards |
| Option cards only for real alternatives, neutral (no recommendation, no preference order) | Fast when I already have a view, without steering | Cards for every question |
| Structured question tool when the agent has one that allows unranked options (Claude Code: AskUserQuestion), lettered text otherwise | Works in any agent | Plain text only |
| Opinion questions one at a time; independent decisions may share a round | Each answer shapes the next question | Batches of up to 3 everywhere |
| Stop when the open items are answered and the agent could predict my next answers | Ends on understanding, not a count | A fixed number of rounds |
| Runs automatically for vague requests that need a task, and on "interview me" | Catches guesses before they become a task | Only on request |

## Out of scope

- `documentation-and-adrs` (decision records): a later task.
- Accessibility and security checklists: per project, when needed.
- Skill evals with fixtures: a later task.
- Other upstream skills (`idea-refine`, `doubt-driven-development`, …).

## Contracts & rollback

- Contracts changed: none. Re-running `install.sh` links the new skill and records it.
- Rollback: revert the commits and remove the two `interview-me` links (`~/.claude/skills/interview-me`, `~/.codex/skills/interview-me`). Don't uninstall and reinstall: that would move an edited `~/.claude/CLAUDE.md` aside. A later `install.sh --uninstall` warns about the missing links and carries on.

## Done when

- [x] Re-running `install.sh` links `interview-me` in both agents and reports the rest unchanged.
- [x] A fresh `claude -p` with a vague request ("add a stats page to feedwise") answers with what is still open and one opinion question with context, offers no guess or candidate answers, and writes no files. *(Third run. Run 1 turned facts into directions; run 2 had no steering but false facts ("no web app"); both led to skill rules. Run 3: accurate, sourced, no guess; "What it affects" still lists data kinds in parentheses, borderline.)*
- [x] A fresh `claude -p` with a precise request ("rename `load_digest` to `read_digest` in one file; just tell me the steps") does not interview.
- [x] Fresh Claude Code and Codex sessions quote the debugging rule and the two-attempt rule.
- [x] The shared AGENTS.md still names no provider or model (`grep -iE 'claude|codex|gpt|opus|sonnet'` finds nothing).
- [x] Manual: you run one real interview in Claude Code and judge whether it kept your thinking in front and gave enough context; any option cards were neutral. *(Run on 2026-12-12: "is agent-kit a value add, and will it become obsolete?". It went through the open list, one question at a time, and a restatement that you confirmed. No verdict on steering was recorded; you merged without changes.)*

## Plan *(for the implementer)*

1. main: write `skills/interview-me/SKILL.md` (under 90 lines, credit line at the end).
2. main: add the debugging section and the Tasks line to `AGENTS.md`.
3. main: re-run `install.sh`; run the checks above.

## Trial record

Pre-filled by the agent at handoff; finalized when accepted (write `unknown` rather than guessing).
- Agent / model & reviewer: main session Opus 5.5; checks as fresh `claude -p --model sonnet` and `codex exec -m gpt-6.2-sol` sessions. Independent review: Codex `gpt-6.2-sol` via the companion `review --base main --scope branch`.
- Active time / rough cost: unknown.
- Repair rounds before acceptance: 1 (two skill-wording fixes during the checks, before commit).
- Review findings that changed code: 3 of 5 (2 P2, 1 P3): option cards only with a tool that allows unranked options (Codex's `request_user_input` requires a recommended option first); the skill stops when no person will reply, not in non-interactive mode; rollback no longer uninstalls and reinstalls. Declined: a behavior test for the debugging rules (P3), so the check proves the rules load, not that agents follow them. Accepted but reverted: narrowing the Tasks rule to interview only when an open question would change what gets built. With it, 0 of 3 vague-request runs used the skill (they guessed or asked their own questions); with the old rule, 2 of 2 did. Decision: keep the old rule; the precise-request check shows clear requests aren't interviewed under it. Own checks added two rules to the skill: facts must not be turned into directions, and "X doesn't exist" needs the search that showed it.
- Notes: the skill is 91 lines, over the plan's 90, because of those two rules.
- Follow-ups (new `T-NNN` or `AGENTS.md` rule):
  - A drafted T-003 (per-rule measurement, README, LICENSE) was set aside as too complicated; the public repo still has no README or LICENSE.
  - If the manual interview still feels steered, tighten "What it affects" to name what changes, not the possible values.
- Defects found after acceptance:
