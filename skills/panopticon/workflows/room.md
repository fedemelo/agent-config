# Room under the limit

| Command | What it does |
| --- | --- |
| `panopticon room [--lane <lane>] [--json]` | The limit, the starts waiting for room, and each running workspace: how it stands, its line, item, PRs, last words, when its rest began, and when Dev Spaces stops it anyway. Changes nothing |
| `panopticon stop <ws> --for <pending start>` | Stops a running workspace to make room for that start, which a tick then starts. Refuses one whose agent works or that has messages queued |
| `panopticon focus [<group>...]`, `focus --clear` | The main lines of work, most important first, by topic group. With groups, puts them in place of the list |

Dev Spaces runs at most 10 of the user's workspaces at once, and only running ones count. Room is freed only when a start needs it: a review request, a repair, review rounds, a wake, a new item. A start that finds no room waits as a pending start, and each tick starts it once there is room. A message sent to it meanwhile is held by panopticon, counted in its `messages_held`, and sent when it starts, since Dev Spaces refuses rather than queues one at the limit. Never send it again.

Ticks free room themselves when nothing is lost: they stop a workspace whose work is finished or set aside, and say so with a `stopped-for-room` event. Tell the user in one line what was stopped and what for. Never ask about those.

## Choosing what to stop

A `room-needed` event means a start waits and only idle work could make room. Choosing is yours. Run `panopticon room --lane <lane> --json`, then go through its `running` list:

1. Never consider a `busy` one.
2. Minor lines before main ones. Among those, prefer a workspace whose last words show it reached a stopping point, such as a PR waiting on CI or a finished task, over one waiting on the user's answer or running a job. When a job may still be running in it, read its screen with `panopticon screen <ws>` first.
3. How long a workspace has rested says little. The most important work is often the one that rested longest, because the user was away.
4. For a start a rule wants on minor work, such as a review request or a minor PR's repair, never stop a main-line workspace.
5. For a start the user asked for (`asker` is `me`), stop a minor-line workspace without asking. Stop a main-line one only with the user's yes.

When one candidate is clearly right, stop it with `panopticon stop <ws> --for <id>` and tell the user in one line: "Stopped *the parser fix* (it was waiting on CI) to start the review of #123."

When nothing you may stop on your own fits, or the choice is close, ask. Open one decision per candidate with `panopticon ask --about <ws> --lane <lane> --kind make-room`, worded so yes means stop it, and say under it what stopping it costs and when Dev Spaces would stop it anyway (`dev_spaces_stops_it_at`): "**21.** Stop *Migrate choose word blocks* (main line 3) for the review of #123? It's waiting on your answer about the model; Dev Spaces stops it in 40 min anyway." Never ask about a workspace whose stopping loses nothing. Run `stop --for` on the first yes. Ticks close the rest as moot once nothing waits.

A `start-waits` event means a start waits and nothing could be stopped for it while no session listened. Report it once, and choose as above if idle work could make room.

## Lines of work

The user's main lines are topic groups, kept with `panopticon focus`. Every other group is minor. When the user says a line became main or minor, or changes their order, run `focus` with the whole new list, most important first, and read it back to them. `room`, `items` and `triage` show each one's line.
