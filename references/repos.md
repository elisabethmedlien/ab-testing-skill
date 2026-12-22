# Repo notes

Setup flags, checks and run commands for repos that have been A/B tested, so the next test on the same
repo starts faster and is measured the same way. Also read `repos.local.md` beside this file if it
exists: it holds the user's private notes and is gitignored.

For a repo not listed in either file, take the setup, checks and run commands from its README,
AGENTS.md or CI workflow in step 2. Afterwards, offer to add a section: to `repos.local.md` for notes
that should stay private (local paths, internal hosts, test accounts), or to this file for notes worth
sharing with everyone who uses the skill.

Each section is optional except **Checks**. Write paths as placeholders, never as one person's absolute
path: `<main-checkout>` for the repo's main clone, `<worktree>` for a variant's worktree.

## example-repo

- **Setup:** `setup.sh <slug> <type> main --link data --install "npm ci --no-audit --no-fund"`
  (`data/` is gitignored, so a fresh worktree has no data without the link.)
- **Conventions:** where the repo's rules live (AGENTS.md, CONTRIBUTING.md, design or domain docs),
  and anything a variant must not forget (a version bump, regenerated files, commit style).
- **Checks** (ideally the same as CI):
  ```
  "build=npm run build"
  "test=npm test"
  "lint=npm run lint"
  "generated=git diff --exit-code -- src/generated/"
  ```
  If the worktrees share the main checkout's virtualenv, point at it explicitly:
  `"pytest=<main-checkout>/.venv/bin/python -m pytest -q"`.
- **Side by side:** how to run A and B at once on different ports, for example
  `PORT=3001 npm run dev` from B's worktree or export (see environment.md).
- **Personal data:** anything in local data files that must stay out of reports.
- **Pushes and PRs:** the GitHub `owner/repo`, and any branch that must never be pushed to (for
  example one that deploys on push).
