<p align="right"><a href="../../skills/no-comments.md">한국어</a> · <b>English</b></p>

[README](../../../README.en.md) › [Docs](../README.md) › no-comments

# no-comments

Delete unneeded comments from a diff or chosen files, and fix the workaround code those comments were excusing at its root cause. A fresh-context reviewer with none of the context the code was written in decides which comments to delete; this skill audits that result and fixes the accepted flags. For constraint comments such as `do not remove`, it offers ways to enforce them in code with types, tests, or lint, and adds them only after approval.

| Field | Value |
|---|---|
| Bucket | engineering |
| Invocation | User-invoked |
| Command | `/gongbang:no-comments [file paths or diff]` |
| Source | [SKILL.md](../../../skills/engineering/no-comments/SKILL.md) |
| Origin | Adapted from the `/no-comments` skill and `comment-sicko` agent in [cursor/plugins](https://github.com/cursor/plugins/tree/ee0b0d82edfc0b352f78943a4703b7866d0f98e6/pstack) pstack (commit `ee0b0d8`). The original is MIT licensed; the full text is in `skills/engineering/no-comments/LICENSE` |

**Contents**: [When to use](#when-to-use) · [Prerequisites](#prerequisites) · [How it works](#how-it-works) · [Output](#output) · [Customize](#customize) · [Related skills](#related-skills)

## When to use

- Before a commit or PR, to strip narration, commented-out code, and comments excusing workarounds from your changes.
- To check whether suppressions such as `eslint-disable` or `@ts-ignore` are hiding real bugs.
- To question whether comments such as `IMPORTANT` or `do not remove` are really needed.

## Prerequisites

- The repo must be a git repository. Without a given scope, the skill uses every change against the base branch (commits, uncommitted changes, and new files), and it checks the history of thinly justified comments with git log/blame.
- The base branch is the branch `origin/HEAD` points to, otherwise `main`, otherwise `master`.

## How it works

1. **Run the reviewer**: It first records the current working tree (uncommitted changes and new files included) as a git tree, so there is a point to revert to. It then passes the full text of `references/comment-reviewer.md` and the scope to a fresh-context subagent. The reviewer deletes comments only, never edits application code, and reports the symbols of workaround code as `KILL`. `KILL` goes in the report only, never into the code. Where a subagent cannot be started, the same session does this in turn.
2. **Audit**: It reviews the reviewer's report and diff. It rejects code edits, edits outside the scope, deletions of comments that should stay, and false flags. On rejection it restores only the files the reviewer changed from the tree recorded in step 1 and reruns once with the reason; a second rejection ends the run as failed. It also looks for lint and TypeScript suppressions the reviewer missed.
3. **Simple fixes**: It directly fixes what is quick, such as deleting a dead path, dropping a parameter, or using the real API. If something needs a new shape, it makes one design sketch.
4. **Root-cause fix**: It makes the smallest root-cause fix within the scope and removes the flagged workaround code. It does not bolt on guards against symptoms. If the root cause is outside the scope, it reports it as remaining work.
5. **Constraint comments**: For comments stating a constraint, such as `do not remove`, it offers the cheapest enforcement among types, runtime checks, tests, and CI lint, and asks you. If you approve, it adds the enforcement and deletes the comment. If not, it deletes the comment and reports the constraint as unenforced. In unattended runs it adds enforcement only if approved in advance when invoked.
6. **Report**: It summarizes the results.

Only five kinds of comments stay. If it is unsure whether one applies, the comment is deleted.

- Legal or license headers
- Non-obvious behavior caused by an external dependency, platform, vendor, or protocol we cannot change
- `// prettier-ignore`, and lint suppressions whose rule is faulty or style-only
- Doc comments that define a public API contract, including doc comments the repo instructions require (for example, JSDoc on every export)
- Issue or RFC links explaining a constraint that code cannot express

If the repo instruction files (AGENTS.md, CLAUDE.md, `.claude/rules/`) require or forbid particular comments, the skill follows them, because they are decisions the team has already agreed on. `TODO`, `FIXME`, and `XXX` do not stay; their content goes into the report as remaining work.

## Output

Changes in the working tree and a report. It does not commit.

| Output | Content |
|---|---|
| Working tree changes | Deleted comments, fixes for accepted `KILL` flags, approved enforcement |
| Report | Number of deleted comments, restored comments and why, reruns, design sketch, fixes made, offered and added enforcement, unenforced constraints, deleted `TODO`/`FIXME`/`XXX` and other remaining work |

## Customize

| What to change | File to edit |
|---|---|
| Comments to keep, what to delete, reviewer report format | `references/comment-reviewer.md` |
| Scope and default base branch, audit criteria, order of fixes and constraint handling | `SKILL.md` |

If your team has comments that must stay, write that in the repo instruction files instead of editing this skill. The skill follows the repo instruction files first. For how to copy and edit a skill, see the [customization guide](../customization.md).

## Related skills

- **set-guidelines**: If you set comment rules in repo rule files or CLAUDE.md/AGENTS.md, this skill follows them.
- **check-guidelines**: After the cleanup, checks whether the changes follow the repo rules.

---

← Previous: [set-guidelines](set-guidelines.md) · [All docs](../README.md) · Next: [building-skills](building-skills.md) →
