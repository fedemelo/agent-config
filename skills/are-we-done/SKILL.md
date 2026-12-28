---
name: are-we-done
description: "Answers one question about the current session: can the user close it now and never come back? Answers yes, or no with everything they would lose or still have to do. Changes nothing, except to clear away the session's leftover trash when that is the only thing left. Use when the user asks if they are done, if they can close the session or tab, or if anything is left."
disallowed-tools: Edit Write NotebookEdit
audience: user
---

The user wants to close this session and forget it. Find out if they can. A yes means they close the tab without reading further, so a wrong yes costs them work they never get back. A wrong no only costs a reply.

**Change nothing**, with one exception below. Don't commit, push, stop processes or finish the work. Report, and the user decides what to do next in this session.

## Check

Go through the whole session, not only the last few turns. Check the state instead of trusting what the session said about it. Run the checks that apply, together:

- **The request.** Every part of what the user asked for is done, including parts asked early on and parts you said you'd come back to. Anything claimed but not verified (tests not run, a fix not tried) counts as not done.
- **Git**, in every repo or worktree the session touched: uncommitted or untracked changes (`git status --short`), commits not pushed (`git log @{u}..` or a branch with no upstream), stashes the session made, and a PR the work needs that isn't open.
- **Running things**: background shells, agents, workflows, monitors, loops and scheduled jobs this session started, and servers or watchers it launched. Say whether each one dies with the session or keeps running after it, and whether that's wanted.
- **Leftovers**: worktrees, branches, temporary files or workspaces the session created that nobody will clean up.
- **Open decisions**: questions the user never answered, options you laid out with no choice made, and assumptions you made that they should know about.
- **Things only the user can do**: run a command, approve or merge something, tell someone, rotate a secret, change a setting.
- **Knowledge that lives only here**: findings, numbers, reasons for a decision, or a plan that nothing outside this session records and that the user or a later session will need.
- **Future work**: follow-ups the session found. Each one needs a home outside this session, like an issue, a note or a PR comment, or the user needs to come back here. If they need to come back, or a later session will need to reference this one, they must name it before closing: suggest a short name (`/rename <name>` in Claude Code, then `claude --resume` finds it).

## Cleanup

When the only thing missing is trash the session left behind, the session is done. Trash is a leftover the session itself created that holds nothing anyone needs and that nothing else uses: scratch files, temporary directories, a worktree or branch whose work is merged or pushed elsewhere. Anything holding unpushed or uncommitted work, or that you can't prove the session created, isn't trash: list it as missing instead.

In that case, and only then, clear it away:

1. Remove everything you can from here yourself.
2. What you can't remove from inside the session, such as the worktree it runs in or the session itself, goes into one command for the user to paste into the terminal right after they exit. Join the steps with `&&` on one line, use absolute paths so it works from any directory, and don't make it ask anything.

When anything else is missing, clean up nothing and list the trash with the other items.

## Answer

Answer at once, with no preamble and no summary of the work.

If nothing is missing, reply with exactly:

```
Yes, you can close it.
```

If only trash was left and you removed all of it, reply with:

```
Yes. I cleaned up the leftovers: <what you removed>.
```

If some of it needs the user, reply with:

```
Yes, once you clean up. Exit, then run:
<the command>
```

Name what you removed yourself, if anything, on a line before the command.

Otherwise start with `No.` and list what's missing, the item that would cost the most if lost first. Each item is one line: what's missing, and the one thing to do about it.

```
No.
- 2 commits on fix-parser aren't pushed. Push, or open the PR.
- The backtest started in the background is still running and dies with this session. Wait for it, or start it with nohup.
- You never chose between a retry and a fallback for the timeout. Decide, or note it on the PR.
```

- Only list what would be lost or would cause trouble if the session closed now. Leave out nice-to-haves, polish and ideas.
- If you can't tell whether something is done, list it as a question to the user rather than answering yes.
- Then stop. The user carries on from there.
