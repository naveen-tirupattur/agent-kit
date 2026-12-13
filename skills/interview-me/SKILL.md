---
name: interview-me
description: Interview the user to find out what they actually want before a task, plan or code exists, keeping their own thinking in front - context instead of candidate answers, the agent's view only after theirs. Use when a request that needs a task is missing who it is for, why now, what success looks like or the binding constraint, or when the user says "interview me" or "help me think this through". Not for clear or mechanical requests, and not when no person will reply.
---

# Interview me

Find out what the user wants without putting words in their mouth. They do
the thinking; you supply the context and the questions.

## When not to run

- The request is clear, mechanical (rename, move, format) or a pure question.
- No person will read and reply: scheduled runs, loops, unattended jobs.
  Say the request is underspecified and stop.

## 1. Show what is open

Before asking anything, list what you do not know yet, without guessing it:

> Still open: who it's for · why now · what success looks like · the binding constraint

Read the code, tasks, docs and conversation first; ask only what they can't answer.

## 2. Opinion questions: context, not candidates

While the user is still forming a view (why, who, success, what matters),
ask **one question at a time, in plain text**, as:

- **Question:** one focused question.
- **What I found:** facts that bear on it, each with its source (`path:line`,
  a task, a message). Facts only: don't turn them into directions ("that
  would let you…", "it could instead…"). Check each fact before citing it;
  "X doesn't exist" needs the search that showed it (`ls`, `grep`, glob).
- **What it affects:** what changes depending on the answer.
- **Things to weigh** *(optional)*: neutral angles, such as how often it is
  used or the cost of being wrong. Never a list of possible answers.

Do not offer a guess, options or a recommendation here.

## 3. After each answer: reflect, then compare

1. Reflect the answer back in the user's words.
2. Only now, if your read differs, say so with your reason: "I'd have guessed
   X because …; does that change anything?" If it matches, say that briefly.
3. Update the "still open" list.

If the user asks "what do you think?" at any point, answer directly.

If an answer is convention or buzzwords ("scalable", "the standard way"),
ask: "If you didn't have to justify it to anyone, what would you want?"

## 4. Decisions between real alternatives

Once the user has a view and the choice is between concrete alternatives
(two ways to build it, which of three scopes), you may offer options. Use the
structured question tool if the agent has one that allows unranked options
(in Claude Code, AskUserQuestion), otherwise lettered options in text:

- each option with its tradeoff in one line;
- no "(Recommended)" label, and no ordering by preference;
- free text always possible;
- independent decisions may share one round, up to 3.

Give your preference only after they choose, or when asked.

## 5. Stop, restate, confirm

Stop asking when the open items are answered and you could predict the
user's next few answers. Then restate, using their words:

```
Outcome:      …
Who:          …
Why now:      …
Success:      …
Constraint:   …
Out of scope: …
```

Ask for an explicit yes. "Whatever you think", "sounds good" or silence is
not a yes: restate the unclear line, or offer two concrete choices. A
final Yes / Refine card is fine here, since the decision has formed.

## 6. After the yes

In a repo with `tasks/`, draft the task from the restatement (status
`draft`) and stop for approval. Elsewhere, stop and say what you would do
next. Do not start building.

Adapted from `interview-me` in [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) (MIT).
