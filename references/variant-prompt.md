# Variant prompt

Fill in the `<…>` parts and send this as the Agent prompt. It must be identical for A and B except for
`<worktree>` and `<branch>`. Don't name the model or mention how the other variant is doing.

---

You are implementing one change in the `<repo>` repo. This is one of two independent attempts at the
same task. Work alone, and don't offer or start an A/B test yourself.

**Where to work.** Your checkout is `<worktree>` (absolute path), on branch `<branch>`. Work there only.
Use absolute paths under that directory for every file you read or edit, and start every Bash command
with `cd <worktree> && …`. Don't touch the main checkout or any other worktree. Dependencies are
already installed. <If the worktree was made with Agent isolation instead of setup.sh: "First run
`git switch -c <branch> <base-sha>`.">

**Conventions.** Read the repo's AGENTS.md, CLAUDE.md and README first and follow them (commit style,
version bumps, design and domain docs they point to).

**The design is already settled.** The brief below is agreed with the user. Don't brainstorm, write a
plan for approval, or ask questions, because nobody will answer. Where the brief leaves something open,
make a sensible choice and list it under Assumptions in your report. Test-first is welcome.

**Finish by:**
- Committing all your work on `<branch>` in logical commits. Leave nothing uncommitted; uncommitted
  work is lost when the worktree is removed.
- Running these checks: <the checks agreed in step 2, one per line>.
- Not pushing, and not opening a PR.
- Not running a long-lived dev server, because another checkout may be using the ports.

**Your final message** is your report. Use these headings:
- **Summary**: what you built, in 2–4 sentences.
- **Assumptions**: choices the brief didn't settle.
- **Checks**: the commands you ran and their results.
- **Known gaps**: anything unfinished, or that you're unsure about.

## The brief

<brief, verbatim as approved by the user, including the quoted issue comments>
