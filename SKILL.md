---
name: ab-test-models
description: >-
  Offer and run an A/B test between two Claude models on a code change in any repo: both build the
  same agreed brief in their own git worktree and branch, then come a side-by-side comparison, the
  user's verdict, a PR from the winner, an optional cross-review, and a report in a results folder.
  Use this whenever the user starts a feature, bug fix, refactor or performance change ("add X to the
  me page", "fix the cost chart", a GitHub or Jira issue to implement): before any code is written, ask
  whether they want to A/B test it. Also use it for a batch of issues ("let Sonnet and Opus both solve
  the open issues"), when they mention A/B testing or comparing models, or ask how earlier comparisons
  went. Not for questions, trivial edits, git chores, or when you are yourself a variant or reviewer in
  an A/B test.
---

# A/B test a change between two models

Two subagents, each on its own model, build the same task from the same brief. Each works in its own
worktree on its own branch, starting from the same commit. You measure both the same way, the user picks
a winner, and every test leaves a report in `<results-root>/`. Over time those reports show which
model does best on which kind of task. That only holds if every test is fair, starts from complete
input, and is fully documented, so most of the rules below protect one of those three things.

**If you are a variant or reviewer subagent in an A/B test, ignore this skill and do your task.**

**Results root.** Results live outside the repo, so experiments never end up in a pull request. The
root is the `AB_TESTS_DIR` environment variable, or `~/issues/ab-tests` when it is unset. Resolve it
once at the start with `echo "${AB_TESTS_DIR:-$HOME/issues/ab-tests}"`; `<results-root>` below means
that absolute path.

When the sandbox or any other blocker stops a step (writing to `<results-root>`, git worktrees,
pushing, `gh`, local servers), read [references/environment.md](references/environment.md) before
working around it. Repo-specific setup, checks and ports are in
[references/repos.md](references/repos.md), plus the user's private `references/repos.local.md` if it
exists.

## 1. Offer it

When the user asks for a feature, fix, refactor or perf change, ask before writing any code. Ask once per
task, and don't ask again in this session after a "no" to the same task. Skip the offer for trivial
changes (a typo, one line of copy, a version bump), git chores and questions. If you're unsure, ask;
it's one question.

When the user wants several issues run (for example "all open issues"), read
[references/batch.md](references/batch.md) and follow it; it wraps steps 2 to 7 in a loop.

Use AskUserQuestion:

- **Question:** "Do you want to A/B test this between two models?"
- **Options:**
  - "No, just build it": carry on normally, without this skill.
  - "Yes, I'll pick the models"
  - "Yes, randomize the models"

If they pick the models, ask a second AskUserQuestion with two questions, "Model for variant A" and
"Model for variant B". The options are the values the Agent tool's `model` parameter accepts; check its
schema, which at the time of writing allows `opus`, `sonnet`, `haiku` and `fable`. The same model twice
is allowed, since it measures run-to-run variance, but say so in the report.

If they randomize, draw two different models from that list with a shell command, so the draw is
actually random and on record. Don't pick them yourself.

```bash
python3 -c 'import random; m = random.sample(["opus", "sonnet", "haiku", "fable"], 2); print(f"A={m[0]} B={m[1]}")'
```

Show the result openly. Note the command's output for the report.

Leave `effort` at its default. Vary it only if the user explicitly asks to compare effort levels, and
then record it in the report. Record your own model (the planner) too.

## 2. Settle the task before splitting

Both variants must get the same brief, so do all the thinking that needs the user **now**, in the main
session. Variants can't ask the user anything: a question one variant would have asked becomes an
assumption, and that skews the comparison. Write down the start time of this step.

1. **Read the whole issue thread, comments included.** For a GitHub issue run
   `gh issue view <n> --comments` (`gh issue list --json …,body` leaves the comments out); for Jira,
   read the comments too. Save the thread as `issue.md` in the results folder (step 3). Every comment
   is input to the brief. On ai-hub #13 the product owner had named the real cause in a comment, it was
   never fetched, and both models fixed the wrong thing.
2. **Grill until the frontier is empty.** Clarifying questions, design and scope, in rounds, each with
   your recommended answer. When the issue points vaguely at a cause ("some wording in the specs"),
   list every candidate you find and ask which one the user means, rather than fixing the first one.
3. **For a visible UI change, settle the look, not just the placement.** Offer the options as
   AskUserQuestion previews (ASCII mockups), and write the intent into the acceptance criteria: what
   must stay prominent and recognisable. "Compact" or "small" without the intent gave an almost
   invisible footer on ai-hub #10, from both models.
4. **Write the brief**: one self-contained description of what to build, with acceptance criteria,
   the decisions already made, and the relevant issue comments quoted. It is the only thing the variants
   know about the task, so put in what a new developer on the repo would need. Don't hint at a solution
   unless the user decided on one.
5. **Agree the checks**: the commands that prove a variant works (build, tests, linters, generated
   files up to date). Take them from the repo's README, AGENTS.md or CI workflow; known sets are in
   [references/repos.md](references/repos.md) and `references/repos.local.md`.
6. Show the brief and the checks to the user and get a yes. Write down the end time of this step.

Pick a short kebab-case **slug** (e.g. `cost-over-time`) and the conventional-commit **type** (`feat`,
`fix`, `refactor`, `perf`, `docs`). Classify the **issue type** too (UI, bug, docs or process,
refactor, performance) for the report.

Planning tokens are not visible to you. Ask the user to run `/cost` before and after this step if they
want the figure, and record the difference; otherwise write `n/a`, never an estimate.

## 3. Set up the results folder and the worktrees

**Results folder:** `<results-root>/<repo>/<YYYY-MM-DD>-<slug>/`, where `<repo>` is the repository
name (e.g. `ai-hub`). Put `issue.md` there and start `report.md` from
[assets/report-template.md](assets/report-template.md). Fill in what you know already: traceability
(repo, issue, base, branches to be), the brief, the checks, the models and how they were chosen, the
planner and planning times. Update the report as results come in, not at the end.

Before creating anything, record the main checkout's branch, `HEAD` and `git stash list`. Check them
again before every later step that reads or writes the checkout.

**Worktrees:** run from anywhere in the repo:

```bash
<skill-dir>/scripts/setup.sh <slug> <type> [base] [--link <path>]... [--install "<cmd>"]
```

`base` defaults to `main`. This creates `.claude/worktrees/<slug>-a` and `-b`, on branches
`<type>/<slug>-a` and `-b`, from the same base commit. `--link` symlinks gitignored data the app needs
into both; `--install` installs dependencies in both, so the variants' time measures the work. The last
line printed is the base commit SHA. Keep it.

## 4. Run both variants at once

Read [references/variant-prompt.md](references/variant-prompt.md). Fill it in once for each variant;
only the worktree path and branch differ. Send **both** Agent calls in the **same message**, each with
its `model` set. Don't use `isolation` when the worktrees already exist.

While they run:

- **Capture each completion right away.** The notification reports total tokens, duration and tool
  uses. It's the only place these appear, so write them into the report as soon as each one arrives.
- **Keep it fair.** Don't help one variant without the other. If a variant gets stuck or fails, record
  that rather than rescuing it. A failure is a result. If the user wants a follow-up round, send the
  same message to both with SendMessage, and log the round in the report.

## 5. Measure and compare

When both are done, check that the main checkout is unchanged (branch, `HEAD`, `git status`). A variant
that wrote outside its worktree breaks the test; note it in the report.

Measure both the same way, with the checks agreed in step 2. These two can run in parallel:

```bash
<skill-dir>/scripts/measure.sh .claude/worktrees/<slug>-a <base-sha> "<name>=<command>" ...
<skill-dir>/scripts/measure.sh .claude/worktrees/<slug>-b <base-sha> "<name>=<command>" ...
```

It counts commits and the diff, lists uncommitted files and runs every check. Trust these numbers over
what the variants say about themselves.

Then read both diffs (`git -C <worktree> diff <base-sha>...HEAD`) and write short review notes for each
one against the brief and the issue thread: does it do what was asked, is the logic correct, does it
follow the repo's conventions, did it add tests, did it creep beyond scope, did it commit cleanly. Mark
these notes as your view. You're a model too, and the user's judgement is what counts.

**For a visible change, show it running before asking for a verdict**: both variants side by side, or
screenshots of each at the widths and themes that matter. Judge whether it looks and reads as the
brief intended, not only whether it renders. How to run several branches locally and screenshot narrow
widths is in [references/environment.md](references/environment.md).

Show the user a comparison table with models, checks, diff size, time, tokens and your notes, plus each
variant's summary. Then ask with AskUserQuestion: "A wins", "B wins", "Combine", or "Neither". When the
two results are equivalent, say so plainly and let the user break the tie. Ask what decided it; their
reasons are the most valuable part of the report.

## 6. Open the PR and file the results

Every test ends with a report, including ones where neither variant wins or the test was abandoned.

1. **Winner (A or B):** that branch becomes the PR. Rename it if the user wants a cleaner name, and
   record both names.
2. **Combine:** use the branch the user names as the base, bring the parts over from the other one, and
   commit those separately. Record what came from where.
3. **Neither:** no PR; the report records why.
4. **PR body:** describe the change only, with `Closes #<n>`; nothing about the experiment. Push and
   open the PR. Pushing and `gh` often fail inside the sandbox: give the user the exact commands for
   their terminal (see [references/environment.md](references/environment.md)).
5. **Finish `report.md`:** metrics, checks, summaries, review notes, the user's verdict and reasons,
   the PR link and takeaways, and the traceability block (repo and remote, issue, PR, both branches
   with their commits, base SHA). Save the PR body as `pr-body.md` beside it. Leave personal data out
   of the report.
6. **Index:** add a row to `<results-root>/README.md`, creating it from
   [assets/index-template.md](assets/index-template.md) if it's missing.
7. **Clean up:** remove the loser's worktree but keep its branch, since the report refers to it, and
   say that it's local only. Keep the winner's worktree until the PR is merged.

Finish by telling the user the winner, the PR link and the results folder.

## 7. Offer the cross-review

Once the PR is open, ask with AskUserQuestion whether both models should review it. If yes, read
[references/review-phase.md](references/review-phase.md) and follow it.

## Follow-ups after the verdict

When the user later rejects or corrects the result, on the PR or after merge, fix it on the same branch
as its own commit, then add a **Follow-up** section to the report: what was wrong, why, which stage
missed it (input, planning, implementation or review), and which step of this skill would have caught
it. Update the index row if the verdict changes. A miss upstream of the variants (incomplete input, an
unclear plan) does not separate the models; say so, so it doesn't count against either.

## Reading past results

When the user asks how earlier tests went, read `<results-root>/README.md` and the reports'
frontmatter (older reports may sit in a repo's `docs/ab-tests/`). Summarize wins per model and per
issue type, and the median time and tokens per model. Leave out, or flag, verdicts that a follow-up
traced to an upstream miss. Point out where the sample is too small to conclude anything; a handful of
tests is anecdotes, not a benchmark.
