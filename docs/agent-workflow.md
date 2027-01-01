# Building features with Noodle

[Noodle](https://github.com/poteto/noodle) takes issues from the kanban board, gives each one to an agent in its own git worktree, and stops for your review. You decide what gets built and what ships; agents do the part in between.

```
Issue → Ready → agent works in a worktree → you review → PR → squash merge → production
 you     you            Noodle                 you       you       you            CI
```

## When to use it

| Work | How |
|---|---|
| Clear scope, and you could write its acceptance criteria now | Noodle |
| Open product or visual questions | Settle them in a normal Claude Code session first, then hand the build to Noodle |
| Needs a real phone, a dashboard, a secret or a release | Do it yourself |

## Before you start

- The root checkout is on `main`, up to date, with no uncommitted changes to tracked files. Agents branch from whatever is checked out, and Noodle won't merge into a dirty checkout.
- `noodle --version`, `claude --version` and `gh auth status` all work. `gh` needs the `project` scope to read and move cards.

While Noodle runs, leave the root checkout on `main`. Do your own work in a separate worktree.

## Build a feature

The examples use issue #123.

### 1. Write the issue

The agent sees the issue's title and body, but not its comments, so put every decision in the body:

```markdown
## Goal
What changes for the person using Tangent, and why.

## Acceptance criteria
- [ ] Behaviour you can check, on web and native
- [ ] What happens when it's empty, offline or fails

## Out of scope
What to leave alone.

## Pointers
SPEC §…, DESIGN §…, "Blocked by #…"
```

Add it to the [board](https://github.com/users/prathamudeshmukh/projects/2). Only issues opened by the repo owner are picked up.

### 2. Move the card to *Ready*

This is your go-ahead. Noodle ignores *Backlog*. Start with one card at a time; at most two agents run at once.

### 3. Start the loop

```bash
git switch main && git pull
noodle start
```

The dashboard opens at http://localhost:3000. The scheduler reads the board and writes an order, then an agent starts in `.worktrees/123-0-execute`. `noodle status` gives a short summary in the terminal. Ctrl-C stops the loop and any running agents.

Move the card to *In progress* yourself; Noodle doesn't.

### 4. Review

Finished work waits on the dashboard's Reviews page. Look at the diff there, then try the app:

```bash
cp .env.local .worktrees/123-0-execute/      # git-ignored, so worktrees start without it
noodle worktree exec 123-0-execute npm run web
```

Read the agent's closing message for anything it says it didn't verify.

> **Request Changes and Dismiss Order both delete the worktree and its branch.** Request Changes doesn't send the agent back to its existing work: the order fails and the work is gone. Use either one only when you want to throw the work away.

To fix something and keep the work, open Claude Code in `.worktrees/123-0-execute`, or edit by hand, then `git commit --amend`. Keep it to one commit; step 6 depends on that.

### 5. Open the pull request

```bash
git -C .worktrees/123-0-execute push -u origin HEAD:feat/short-name
gh pr create --head feat/short-name
```

Move the card to *In review*. If CI or a reviewer needs a change, amend in the worktree and push again with `--force-with-lease`.

Squash merge when CI passes. Merging to `main` starts a production release, so move the card to *Done* only after CI's *Promote to production* job succeeds.

### 6. Close the order

```bash
git pull
git cherry main 123-0-execute
```

| Output | Meaning | On the Reviews page |
|---|---|---|
| Line starts with `-`, or nothing | `main` already has this work | **Approve & Merge**. Nothing is merged; the order just closes. |
| Line starts with `+` | `main`'s version differs, for example because the PR was edited on GitHub | Check that the PR really merged, then **Dismiss Order** |

Don't press **Approve & Merge** before the PR has merged. It would merge into your local `main` and skip the PR.

With no agents running, `noodle worktree prune` removes the leftover worktree. It also removes worktrees that have no commits yet, so it can delete one an agent has just started in.

## Bigger features

For work that spans many areas, plan first:

1. Settle the product and visual decisions in a session, and record them in `SPEC.md` or `DESIGN.md`.
2. Run `/plan` to write phases to `brain/plans/`, and merge the plan through a PR.
3. Open one issue per phase. Put the path to its phase file in the body, and say which issue blocks it.
4. Move phases to *Ready* as their blockers reach production.

The scheduler may also answer a large, vague issue with a planning order instead of code. Review that plan the same way.

## Teaching the agents

`brain/` holds notes that agents read at the start of a session.

| Command | When |
|---|---|
| `/reflect` | After a session where you corrected something |
| `/ruminate` | Now and then, to find patterns in past sessions |
| `/meditate` | When notes pile up, to prune them and improve the skills |

The repo is public. Read changes to `brain/` before pushing them.

To change how agents work, edit these:

| File | Controls |
|---|---|
| `.agents/skills/schedule/SKILL.md` | What gets picked, and in what order |
| `.agents/skills/execute/SKILL.md` | How work is done, checked and committed |
| `.noodle.toml` | Model, number of agents, permissions |
| `adapters/` | How the board is read and cards are moved |

Keep `mode = "supervised"`. In `auto`, finished work merges into your local `main` without review.

## Troubleshooting

| Problem | Try |
|---|---|
| Nothing gets scheduled | Run `adapters/backlog-sync`. No output means no card is *Ready* or *In progress*, or you didn't open the issue. |
| `gh` says a scope is missing | `gh auth refresh -s project` |
| "root checkout has uncommitted changes" | Commit or stash changes to tracked files in the root checkout |
| "not on main branch" | `git switch main` in the root checkout |
| An issue keeps failing | Move the card back to *Backlog*, then make the issue smaller or clearer |
| Noodle's state looks wrong | Stop the loop and push any work you want to keep, then `noodle reset`. It clears `.noodle/`, including pending reviews. |
