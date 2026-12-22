# ab-test-models: A/B test Claude models on real code changes

A [Claude Code](https://docs.claude.com/en/docs/claude-code) skill that lets two Claude models build
the same change side by side, so you can compare them on your own repos and tasks instead of on
benchmarks.

For each task, the skill:

1. **Offers** an A/B test when you start a feature, fix, refactor or performance change. Answer
   "No, just build it" and Claude carries on as normal.
2. **Asks for the models.** You pick them (Opus, Sonnet, Haiku, Fable; the same model twice measures
   run-to-run variance), or Claude draws two at random.
3. **Settles the brief with you first.** It reads the whole issue thread, comments included, asks its
   clarifying questions, and agrees the acceptance criteria and checks with you. Both models get
   exactly the same brief and can't ask you anything later.
4. **Sets up two git worktrees** on their own branches (`<type>/<slug>-a` and `-b`) from the same base
   commit, and runs both models in parallel.
5. **Measures both the same way:** diff size, commits, uncommitted files and every agreed check, plus
   time and tokens. Then it reviews both diffs and, for UI changes, shows them running.
6. **Asks for your verdict** (A, B, combine or neither) and why.
7. **Opens a PR from the winner.** The PR describes the change only, nothing about the experiment.
8. **Offers a cross-review,** where both models review the winning PR independently.
9. **Writes a report** with the brief, metrics, review notes, your verdict and takeaways, and adds a
   row to an index.

Over time, the reports show which model does best on which kind of task.

## Requirements

- Claude Code, with subagents (the Agent tool and its `model` parameter)
- git (worktrees), bash and python3
- [`gh`](https://cli.github.com/), logged in, if you work from GitHub issues and open PRs

## Install

Clone the repo, then symlink it into your personal skills folder:

```bash
git clone git@github.com:elisabethmedlien/ab-testing-skill.git ~/dev/ab-testing-skill
mkdir -p ~/.claude/skills
ln -s ~/dev/ab-testing-skill ~/.claude/skills/ab-test-models
```

The link's name, `ab-test-models`, must match the `name` in `SKILL.md`. You can clone anywhere; only
the link has to sit in `~/.claude/skills/`.

**Check it:** start a new Claude Code session and type `/ab-test-models`, or ask "what skills do you
have?". The skill should be listed.

**Update:** `git -C ~/dev/ab-testing-skill pull`. The symlink means the new version is live in the
next session.

**Uninstall:** `rm ~/.claude/skills/ab-test-models` (removes the link only).

## Where results are stored

Every test writes its results **outside the code repo**, so experiments never end up in a pull request.

The default results folder is `~/issues/ab-tests/`. To use another folder, set `AB_TESTS_DIR`. The
most reliable place is your Claude Code user settings (`~/.claude/settings.json`), so that Claude's
shell always sees it:

```json
{
  "env": {
    "AB_TESTS_DIR": "/Users/<you>/Documents/ab-tests"
  }
}
```

Exporting it in your shell profile also works, as long as Claude Code is started from that shell.

The layout:

```
<results-root>/
├── README.md                         # index: one row per test (created on first use)
└── <repo>/
    ├── <YYYY-MM-DD>-<slug>/
    │   ├── report.md                 # full report; YAML frontmatter holds the figures
    │   ├── issue.md                  # the issue thread, comments included
    │   └── pr-body.md                # the PR description that was used
    └── <YYYY-MM-DD>-batch-<name>.md  # roll-up when several issues were run in one go
```

**Tip:** make the results folder a git repo, so the reports have history. A shared repo lets a team
pool its results. One test is a single sample, and the reports become useful when read together.

Inside the Claude Code sandbox, writing outside the project is often blocked. Claude then builds the
folder in its scratchpad and gives you a single `cp -R …` command to run.

## Using it

Just work as usual. The skill triggers on its own when you start a change:

- "Implement issue #12"
- "Fix the cost chart on the overview page"
- "Let Sonnet and Opus both solve the open issues" (batch mode: one test per issue, plus a roll-up)
- "How did the earlier A/B tests go?" (summarises wins per model and issue type, median time and
  tokens, and warns when the sample is too small)

You can also start it explicitly with `/ab-test-models`.

What you'll be asked, in order:

1. Whether to A/B test, and which models
2. Clarifying questions about the task, then to approve the brief and the checks
3. Your verdict, once both results are measured and shown
4. Whether to run the cross-review

**Things you may need to run yourself.** Claude Code's sandbox often blocks pushing, `gh`, starting
local servers and writing to the results folder. When that happens, Claude gives you the exact command,
and you can run it in the session with the `!` prefix (for example `! gh issue view 12 --comments`).
The workarounds are in [references/environment.md](references/environment.md).

**Clean-up:** the worktrees live in `<repo>/.claude/worktrees/`. The losing worktree is removed and its
branch kept locally (the report refers to it). The winning worktree stays until the PR is merged.
Add `.claude/worktrees/` to the repo's `.gitignore` if it isn't covered already.

## Notes for your repos

Tests go faster and are measured more consistently when Claude knows a repo's setup, checks and run
commands. [references/repos.md](references/repos.md) has a template section. For your own repos:

- **Private notes** (local paths, internal hosts, test accounts): put them in
  `references/repos.local.md`. It is gitignored, and the skill reads it when it exists.
- **Notes worth sharing:** add a section to `references/repos.md` and open a PR.

Claude offers to add a section after the first test on a new repo.

## What's in the repo

| Path | Purpose |
|---|---|
| `SKILL.md` | The skill: the full flow Claude follows |
| `references/variant-prompt.md` | The prompt both models get (identical except for the worktree path) |
| `references/batch.md` | Batch mode for several issues |
| `references/review-phase.md` | The optional cross-review |
| `references/environment.md` | Sandbox workarounds: pushing, `gh`, worktrees, local servers, screenshots |
| `references/repos.md` | Per-repo setup and checks (template; add your own) |
| `scripts/setup.sh` | Creates both worktrees and branches from one base commit, links data, installs dependencies |
| `scripts/measure.sh` | Measures a variant: commits, diff, uncommitted files, and every check |
| `assets/report-template.md` | The report each test fills in |
| `assets/index-template.md` | The results index |

## Contributing

Issues and PRs are welcome, especially lessons from real tests. Most rules in `SKILL.md` come from a
test that went wrong. Keep the skill model-neutral: never steer one variant differently from the other.

## License

MIT, see [LICENSE](LICENSE).
