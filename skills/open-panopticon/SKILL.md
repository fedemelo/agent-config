---
name: open-panopticon
description: Opens panopticon the way the user works with it: in herdr, in the workspace of the canals checkout, one tab per lane, each with its Claude Code session on the left and that lane's feed on the right. Opens only the lanes not open yet. Use when the user asks to open, start or set up panopticon, or its lanes, sessions or feeds.
disable-model-invocation: true
environment: owned-machine
audience: user
---

This is how panopticon is meant to run, so a fix that breaks this layout, or makes one of its panes useless, is a regression.

## The layout

Two tabs in the herdr workspace of `~/canals`, the repo the workspaces work on. The sessions run there, not in the panopticon repo, wherever this skill is run from.

| Tab | Left pane | Right pane |
| --- | --- | --- |
| `panopticon work` | `/panopticon`: the work lane, everything but the PRs others asked the user to review | `panopticon feed --lane work`: the lane's open decisions, and nothing else |
| `panopticon reviews` | `/panopticon reviews`: the reviews lane, the PRs others asked the user to review | `panopticon feed --lane reviews`: the reviews ready for the user apart from those not ready yet, each with its PR's number, author, approvers and title, then the lane's decisions |

The user talks to each session on the left and reads the right to see what waits on them without asking. The feeds never repeat what the sessions say. The ticks run under launchd whatever is open. The sessions are where judgment happens, and each listens to its lane's inbox.

## Opening it

Run `~/.claude/skills/open-panopticon/open.sh`. It:
- checks that `devspaces` is logged in;
- finds the herdr workspace of `~/canals`, or creates it;
- opens each lane whose tab isn't there yet.

A lane whose tab exists is left as it is, even when its session ended; say so, and the user closes the tab before running it again.

If it stops because `devspaces` isn't logged in, pass on the steps it prints. The user runs the login with `!` in front, since signing in goes through their browser.

Then check that each lane it opened came up: `herdr agent read <session pane>` shows the slash command and the session's first steps, and `herdr pane read <feed pane>` shows the feed. The reviews feed reads Dev Spaces and GitHub before drawing, so give it a minute. herdr may report a startup timeout for a session that started fine; what the pane shows is what counts.

Report in a few lines what was opened or already open, and anything the sessions or feeds show that needs the user, such as an urgent decision.
