# Running A/B tests inside the Claude Code sandbox

What blocked the ai-hub batch (December 2026) and what worked. When a step fails on a sandbox
restriction, tell the user which one it hit and give them the exact command; changing the sandbox is
their decision.

## The user's shell

Commands for the user go in a code block, to run with the `!` prefix. Their shell is zsh, and its
working directory may differ from yours:
- Use absolute paths, never paths relative to the repo.
- zsh does not split `$var` into words, so `for p in "a b c"; do set -- $p` breaks. Use a small
  function with positional arguments instead: `pr() { …$1…$2…; }; pr 10 issue-10-footer`.

## GitHub

- `gh` can fail inside the sandbox (TLS errors), and the GitHub connector can be refused by an
  organisation's token policy. Ask the user to run `gh` and write the output to a file in your
  scratchpad, then read it.
- Pushing: the sandbox denies github.com, and the user's SSH key may be rejected. HTTPS with `gh`'s
  credentials works without changing any config:
  ```
  git -C <repo> -c credential.helper='!gh auth git-credential' push https://github.com/<owner>/<repo>.git <branch>
  gh pr create --repo <owner>/<repo> --head <branch> --base main --title "<title>" --body-file <file>
  gh pr edit <n> --repo <owner>/<repo> --body-file <file>
  ```

## Worktrees and the main checkout

- `.git/worktrees` can be read-only in the sandbox, so `setup.sh` may fail. Fallback: Agent
  `isolation: "worktree"`. It branches `worktree-agent-<id>` from the main checkout's `HEAD`, so make
  sure `HEAD` is the base, and have the variant run `git switch -c <branch> <base-sha>` first.
- Removing worktrees: the directories go, but the sandbox may keep the `.git/worktrees` entries. Ask
  the user to run `git worktree prune`, then delete the empty branches.
- The main checkout can change under you. On ai-hub something ran `git stash -u` (taking the untracked
  results with it) and switched branches mid-run. Check branch, `HEAD`, `git status` and
  `git stash list` before each step that relies on them, and never keep results only as untracked
  files in the repo.

## Running branches locally

- Local port binding is often blocked: give the user the command that starts the servers.
- Don't run a branch's server from the main checkout. It serves whatever is checked out, and that can
  change. Export each branch and run each export on its own port:
  `git archive <branch> | tar -x -C <dir>`. Stop them afterwards with `pkill -f "<server command>"`.
- Test data that changes the layout (for example more cards) goes into the export only, never into a
  branch.

## Checking in Chrome

- The window won't shrink below about 500 px. To check a width, fetch the page and render it in a
  same-origin iframe at that width: `fr.srcdoc = await (await fetch(path)).text()`. This works even
  when the app forbids framing, and you can measure inside it (`fr.contentDocument`).
- For a desktop screenshot in a narrow window, render the iframe at full width and scale it with
  `transform: scale(…)`.
- Close the tabs you opened when you're done.

## Files outside the project

Writing to `<results-root>` (outside the project) is usually blocked. Build the folder in the scratchpad at the same relative path,
give the user one `cp -R <scratchpad>/<folder>/. <results-root>/<…>/` command, then verify it
landed (`ls`, `grep`).

## Figures you can't see

- Subagent tokens, duration and tool uses arrive only in each completion notification.
- Your own tokens (planning, orchestration, browser checks) are not visible; ask the user for `/cost`
  readings, or record `n/a`.
- The effort level may not be exposed; record it as "default, not shown" rather than guessing.
