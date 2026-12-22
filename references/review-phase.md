# Cross-review: both models review the PR

Each model reviews the winner's PR once, read-only and independently, from the same brief. The point is
a second and third opinion that isn't anchored on yours, plus another comparison of the two models, this
time as reviewers.

1. **Brief the reviewers.** One Agent call per model, both in the same message, in the background. Give
   each: the repo path, the PR number and branch, the base commit, the full issue thread (`issue.md`,
   comments included), the agreed brief, and what to check (correctness, the brief and the issue
   comments, conventions, accessibility and responsive behaviour for UI, tests, scope). Tell them to stay
   read-only: no checkout, edits, commits, pushes or GitHub comments; `git diff` and `git show <branch>:`
   are enough. Ask for findings ranked by severity with file and line, and a verdict (approve or
   request changes).
2. **Capture each reviewer's tokens, duration and tool uses** from its completion notification.
3. **Merge the findings** into one list, each marked with which model found it (or both). Note where
   the two verdicts disagree.
4. **Check visible changes in the browser** and show the user screenshots at the widths and themes that
   matter. Judge prominence and look against the brief's intent, not only "it renders" (see
   [environment.md](environment.md) for running branches and narrow widths).
5. **Take the findings to the user.** Design and wording findings are their call: ask, rather than
   dropping them as nits. On ai-hub #10 two skipped findings ("links look like body text", "email no
   longer visible") were exactly what the user later rejected.
6. **Apply the agreed fixes** as their own commits on the PR branch, run the checks again, update the PR
   body if it no longer matches, and give the user the push commands.
7. **Record it in `report.md`** under "Review phase": cost per reviewer, both verdicts, every finding
   with who found it, which fixes were applied and which were not (with why), and the fix commits.
