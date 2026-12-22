---
date: <YYYY-MM-DD>
repo: <owner/repo>
issue: <#n or none>
slug: <slug>
type: <feat|fix|refactor|perf|docs>
issue_type: <UI|bug|docs/process|refactor|performance>
base: <base sha>
selection: <chosen|random>
planner: { model_id: <your model ID>, plan_minutes: <n>, plan_tokens: <n or n/a> }
a: { model: <alias>, model_id: <full model ID>, branch: <type>/<slug>-a, duration_s: <n>, tokens: <n>, checks_passed: <n>/<total> }
b: { model: <alias>, model_id: <full model ID>, branch: <type>/<slug>-b, duration_s: <n>, tokens: <n>, checks_passed: <n>/<total> }
winner: <a|b|combined|neither|abandoned>
pr: <url or none>
upstream_miss: <none|input|planning>  # set by a follow-up if the result was later traced to an upstream miss
---

# A/B test: <task in plain words>

<One or two sentences: what was built, which models competed, who won and the main reason.>

## Traceability

- **Repo:** `<owner/repo>`, local clone `<path>`, remote `<url>`
- **Issue:** <link> (thread with comments saved as `issue.md`)
- **PR:** <link>, branch `<branch>` (<commits>)
- **Other branch:** `<branch>` (<commits>), kept locally
- **Base:** `<sha>` on `<base branch>`

## Setup

- **Date:** <YYYY-MM-DD>; planning <HH:MM> to <HH:MM>, variants started <HH:MM>
- **Planner:** <your model>, effort <level or "default, not shown">; planning tokens <n or n/a>
- **How the models were picked:** <chosen by the user | random draw: `A=… B=…`>
- **Variant effort:** default <or the levels, if the user asked to vary them>
- **Same model twice:** <no | yes, so this measures run-to-run variance>

## Brief

Both variants got this brief, word for word:

> <brief, including the quoted issue comments>

**Checks agreed:** <name: command, one per line>

## Results

| | A | B |
|---|---|---|
| Model | <alias> (`<model id>`) | <alias> (`<model id>`) |
| Branch | `<type>/<slug>-a` | `<type>/<slug>-b` |
| Duration | <m:ss> | <m:ss> |
| Tokens | <n> | <n> |
| Tool uses | <n> | <n> |
| Commits | <n> | <n> |
| Files changed | <n> | <n> |
| Lines + / − | <+n / −n> | <+n / −n> |
| Uncommitted files | <n> | <n> |
| <check> | <PASS/FAIL (detail)> | <PASS/FAIL (detail)> |

Duration, tokens and tool uses come from the subagent's completion notice. The rest comes from
`measure.sh`. **Totals:** planning <time>, <tokens or n/a>; implementation <time per model>,
<tokens per model>; total <…>.

<If there were follow-up rounds: list each message sent to both, and what changed.>
<If anything broke fairness (a variant wrote outside its worktree, one was helped, an error in the
setup): say so here.>

## Variant A: <alias>

**Its summary:** <from its report>

**Its assumptions:** <list>

**Review notes (Claude's view):** <does it do what the brief and the issue asked, correctness,
conventions, tests, scope>

## Variant B: <alias>

**Its summary:** <from its report>

**Its assumptions:** <list>

**Review notes (Claude's view):** <…>

**Seen running:** <screenshots or side-by-side, the widths and themes checked, or "not a visible change">

## Verdict

- **Winner:** <A (alias) | B (alias) | combined | neither>
- **Why, in the user's words:** <their reasons>
- **What the other variant did better:** <if anything>

## Outcome

- **PR:** <link>
- **Losing branch:** `<branch>`, kept locally, worktree removed.
- <If combined: what came from which branch>

## Review phase

<Only if run. Cost per reviewer (tokens, time, tool uses); both verdicts; every finding with who found
it; fixes applied and not applied (with why); fix commits.>

## Follow-ups

<One entry per later correction: the feedback, what was wrong and why, the stage that missed it (input,
planning, implementation or review), the step that would have caught it, and the fix commit.>

## Takeaways

<One to three lines on what this says about these models for this kind of task. Keep it modest, since
it's one sample. If a follow-up found an upstream miss, say that it does not separate the models.>
