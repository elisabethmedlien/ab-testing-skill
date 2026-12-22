# Batch mode: several issues in a row

Use this when the user wants a set of issues A/B tested (for example "all open issues"). Each issue is
still its own test with its own brief, worktrees, report and PR; batch mode only adds the loop and a
roll-up.

1. **Fetch every issue with its comments up front.** For GitHub:
   `gh issue list --state open --json number,title,labels,body,comments` (the `comments` field is
   what `body` alone leaves out), or `gh issue view <n> --comments` per issue. If `gh` can't run in the
   sandbox, ask the user to run it with `!` and write the output to a file you can read. Show the user
   the list and agree the order and which issues are in scope.
2. **Agree the models once** for the whole batch (step 1 of the skill), unless the user wants them
   drawn per issue.
3. **Run steps 2 to 7 of the skill for one issue at a time.** Grill each issue separately with the
   user; one issue's answers never carry over to the next. Give each issue its own results folder,
   `~/issues/ab-tests/<repo>/<YYYY-MM-DD>-<slug>/`. At the start of each issue, check the main
   checkout's branch, `HEAD` and stash list again.
4. **Write the roll-up** as `~/issues/ab-tests/<repo>/<YYYY-MM-DD>-batch-<name>.md`:
   - one row per issue: issue and type, PR, plan time, tokens and time per model, checks, verdict;
   - totals per model (tokens, time), and the share of wins;
   - known gaps (figures marked n/a, effort not exposed, verdicts later traced to an upstream miss);
   - takeaways, kept modest: a handful of issues is anecdotes, not a benchmark.
   Add one index row per issue to `~/issues/ab-tests/README.md`, plus one for the roll-up.
