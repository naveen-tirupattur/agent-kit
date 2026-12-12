---
name: explain-diff
description: Explain a code change in plain language - what changed and why, the order to read it in, the risky spots and how to check it. Use when asked to explain, walk through or summarize a diff, branch, pull request or commit range, or before reviewing a change someone else (or another agent) wrote.
---

# Explain a diff

Explain what the change does, from the diff and its task. This is not a bug
hunt: report what the code shows, and leave verdicts to a review.

## 1. Find the change

- **Pull request number:** `gh pr diff <n>` and
  `gh pr view <n> --json title,body,commits,files`.
- **Commit or range given:** use it (`git show <sha>`, `git diff <a>..<b>`).
- **Nothing given:** the current branch against `main`:
  `git diff main...HEAD`. If the working tree also has changes
  (`git status --short`), explain those in a separate section.

Size it first with `--stat` and list the commits (`git log --oneline <range>`).

**Intent:** take the task number from the branch name or commit scopes
(`t-NNN`, `T-NNN`) and read `tasks/T-NNN-*.md` or `tasks/done/T-NNN-*.md` if
it exists. Commit messages and the PR body are the other sources.

## 2. Read

Read the whole diff. Where a hunk only makes sense in context, read the
surrounding code at that revision (`git show <rev>:<path>`). Take line
numbers for the new version from the hunk headers (`@@ -a,b +c,d @@`).

## 3. Write

Use these sections, in this order:

**Summary.** Two or three sentences: what is different afterwards for a
user, caller or operator.

**Read in this order.** A numbered list. Group hunks by idea, not by file.
Start with what everything else depends on (data model, contract, schema),
then behavior, then wiring, then tests. For each item: what changed, why,
and at least one `path:line` reference.

**Behavior impact.** `before → after` for users, callers, persisted data,
config and CLI output. Write "none" where there is none.

**Risky spots.** Contract or schema changes, persisted state, error paths,
concurrency, security-relevant input handling, and behavior the tests do
not cover. Say why each one is risky; do not judge whether it is correct.

**How to verify.** Exact commands and manual steps that would show the new
behavior working.

**Unclear.** Questions the diff, task and commits cannot answer.

## Rules

- Every claim about code cites a `path:line` (new-version line numbers), in
  every section. Commits, the PR body and the task are cited only for intent.
  If you did not read a file closely enough to cite lines, say so in that
  item rather than citing the file alone.
- If the intent is not evident, write "intent unclear" rather than guessing.
- Plain words; define a term the first time it appears.
- Cover trivial changes (formatting, renames, moves) in one line together.
- For a large change (more than about 15 files or 800 changed lines), explain
  it area by area and offer a visual version with the `visual-explainer`
  skill.
- Answer in the reply. Write a file only if asked.
