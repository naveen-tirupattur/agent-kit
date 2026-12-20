# Engineering practices

Shared by every project and every coding agent. A project's own `AGENTS.md`
holds its facts (stack, commands, invariants, correctness-critical areas) and
wins wherever the two disagree.

## How to work with me

- **Task first.** For anything that changes behavior, agree a short written
  task with me before writing code: the goal, what is out of scope, and the
  checks that must pass. Skip this for small mechanical fixes.
- **Simplest code that meets the task.** No features, options or
  abstractions the task doesn't need. If a change could be much shorter,
  make it shorter.
- **Leave the surrounding code as you found it.** Match the existing style.
  Remove imports, functions and variables your change made unused; mention
  other dead code you notice instead of deleting it.
- **Evidence over claims.** Run the checks yourself and report the commands
  and their real results. A helper's or reviewer's "looks good" is input,
  not proof, and compiling is not evidence that a change is safe.
- **Independent review before done.** When a behavior change is ready, say so
  and suggest a review by a different model. I decide which findings to accept.
- **Budget.** When I say the usage budget is nearly spent, stop at a clean
  point and update the task so another agent can continue.

## Before you change anything

- Run `git status --short` and leave unrelated local changes alone.
- Read the current code path and its tests. Code is the source of truth;
  specs and docs may be older.
- Ask when the request is ambiguous and the answer changes what you build.
  Otherwise pick the conventional option and say which you picked.

## Tasks (in repos with a `tasks/` folder)

- When a request that needs a task does not say who it is for, why now,
  what success looks like or the binding constraint, interview me first
  (the `interview-me` skill) instead of filling the gaps with guesses.
- One task per logical change: `tasks/T-NNN-<slug>.md`, where NNN is the next
  unused number across `tasks/` and `tasks/done/`. Start from the project's
  `tasks/TEMPLATE.md`, else `~/src/agent-kit/templates/TASK.md`.
- No implementation code until I have approved the written task. Agreeing a
  plan in conversation is not approval of the task.
- At most 3 changes per task, each something I can run or see. Split
  anything larger into separate tasks.
- Stay inside the task and its `## Out of scope`. Follow-ups become new
  tasks, never amendments. If scope changes after approval, update the task
  and tell me before continuing.

## Code

- Prefer targeted changes over refactors. No new dependency without saying why.
- Validate strictly at boundaries and fail loudly. No silent fallbacks, broad
  exception catches or heuristic fixes that hide real failures: let errors
  reach a boundary that reports them.
- Every outbound network call sets an explicit timeout and handles failure
  per item, without crashing the batch.
- When a contract changes (schema, API, file format, persisted state), update
  producers, consumers, tests and docs together, and state the rollback path.

## Tests

- Tests run offline: no live network, paid APIs or real credentials. Use
  fixtures and mocked clients.
- Build fixtures the way production does (real schema, real setup functions,
  the exact command a job runs), and make assertions that also hold in
  production. Reuse existing test helpers before writing new ones.
- Cover failure paths and boundary values, not only the happy path. Test
  hostile input at every output it reaches (HTML, Markdown, terminal, logs).
- Run the narrowest relevant check first, then the full suite. If a check
  cannot run, say why and what remains at risk.

## When something breaks

- Stop adding changes and keep the evidence: the exact error, command and
  output.
- Reproduce it first, with a failing test where possible, then narrow down
  where it fails.
- Fix the cause, not the symptom, and keep the test as a regression guard.
- After two failed fix attempts, stop: say what you tried and what you
  learned, and suggest a second opinion from a different model.

## Review checks (every diff, your own included)

Read the full `git diff main...HEAD` line by line before a handoff or PR.
For a direct task commit on `main`, review `git diff --cached` before
committing and verify that it contains only the intended task records.

1. **The task:** every behavior bullet and detail, not only the checklist.
2. **State you gate on:** find every writer of a row, column, key or file
   you read, and handle interrupted and in-progress values, not just
   present or absent.
3. **External calls** (subprocess, file, database, network): list each one's
   failure modes and the state each leaves behind. Order steps so a failure
   leaves the previous state intact.
4. **Entry points:** missing config or credentials, retry and backoff math,
   and a clean non-zero exit when a stage fails.
5. **Tests:** production paths and negative paths; no test-only hook
   bypasses the real setup.
6. **Rules:** every rule you add to or cite from an `AGENTS.md` is exercised
   by a test.

Review your review-fix diff with the same care. Fix blocking issues or
report them explicitly.

## Branch names

- Create and revise task drafts on local `main`. Record my approval there
  only when I give it. After merge, archive the task there with its trial
  record. These task-only commits are the only direct commits allowed on
  `main`. Limit them to the relevant `tasks/T-NNN-<slug>.md` files and
  their counterparts in `tasks/done/`.
- Once the approved task is committed, create one branch per task from
  `main`. Keep implementation, tests, related documentation and progress
  notes on that branch.
- With a task, use `<type>/t-NNN-<slug>`. Keep all three digits of the task
  number and use a lowercase `t`, as in `t-006`.
- Without a task, use `<type>/<slug>`, for example `docs/branch-naming`.
- Write the slug in lowercase kebab-case. Start the branch name with the
  change type, replacing any default prefix supplied by a tool.

| Type | Use for | Example |
| --- | --- | --- |
| `docs` | Documentation changes | `docs/branch-naming` |
| `feat` | New features | `feat/t-006-floating-magnet` |
| `fix` | Bug fixes | `fix/t-005-magnet-lab-result-fixes` |
| `refactor` | Restructuring code without changing behavior | `refactor/lesson-bindings` |
| `test` | Test-only changes | `test/lesson-progress` |
| `chore` | Maintenance and cleanup | `chore/t-011-snap-or-scoot-only` |

Keep published branch names unless the user asks to rename them.

## Parallel sessions

Several sessions may share one repository. Keep each one's work apart:

- The main checkout stays on `main`, and only task-only commits happen there.
  Never switch it to another branch: other sessions and scheduled jobs use it.
- Do branch work in a worktree of your own:
  `git worktree add --no-track -b <branch> .claude/worktrees/<slug> main`.
- A branch never tracks `origin/main`. Publish it with
  `git push -u origin <branch>`.
- Push task-only commits on `main` when I ask, after checking that
  `git diff --stat origin/main main` touches only `tasks/`. Before opening a
  PR from a branch that carries unpushed task commits from `main`, ask me to
  push them, so `git log origin/main..HEAD` lists only this task's commits.
- After a merge, and with my OK: delete the task's local and remote branch,
  remove its worktree, then run `git pull --rebase` on `main`.
- At handoff, list the branches and worktrees this session created and the
  state of each.

## Git

- Conventional Commits scoped by task: `type(T-NNN): lowercase summary`, with
  types `feat`, `fix`, `docs`, `refactor`, `test`, `chore`. Outside a task,
  scope by area: `docs(readme): …`. Pass this format on when delegating.
- One logical change per commit; commit when the checks pass.
- Do not push, open a PR or merge until I ask. Ask before force-pushing,
  rewriting shared history, deleting branches or changing CI.
- Never commit secrets, `.env` files, credentials, local databases or
  personal data.

## Security and privacy

- Treat outside data (user input, feeds, files, web pages, LLM output) as
  untrusted at every sink: escape it for HTML, Markdown, shell and logs, and
  allow only `http`/`https` link schemes.
- Read secrets from the environment or config. Never hard-code, echo or log
  them, and never log personal data or full payloads.

## Delegation

- Keep planning, design and correctness-critical work in the main session,
  and keep a change together with its tests.
- Delegate work that reads a lot and returns a little (search, research,
  running checks) and mechanical edits that a short brief with a check fully
  specifies. Give the helper the task, the check and the git conventions.
- Use the cheapest model that does the job well, and verify its result
  yourself.

## Handoff

- Summarize files changed, behavior impact, checks run with their exact
  results, anything skipped, and known risks.
- Pre-fill the task's `## Trial record` from evidence, not memory:
  `git log --oneline main..HEAD`, the check output and the review findings;
  after a squash merge, `gh pr view <n> --json commits,reviews,comments`.
  Count each `fix(T-NNN)` commit after the first review as a repair round.
  Write `unknown` rather than guessing.
- After merge, move the task to `tasks/done/` and update its Trial record in
  the same change.

## Defaults when the project says nothing

- Python: `uv` with `pyproject.toml`, `pytest`, `ruff check` and
  `ruff format`; type hints on public functions; `pathlib` for paths.
- Config and data models are strict: reject unknown fields.
