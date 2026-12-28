# Work items

| Command | What it does |
| --- | --- |
| `panopticon items [--due] [--json]` | The user's work items by state. `--due` lists only the items that wait: deferred ones waiting on the user, and active ones whose PRs ended waiting on your check. `--json` gives each item's links, workspaces, to-dos, summary, blocker, pick-up and why it waits, if it does |
| `panopticon item show <item>` | One item as markdown: links, workspaces, state, to-dos, summary |
| `panopticon item new`, `item edit <item>` | Add an item by hand, or edit one in `$EDITOR` |
| `panopticon item attach <item> <workspace>...` | Puts existing workspaces in the item, moving any from another item, and adds their PRs to its links. Use it when work began outside the item, such as in another session. `item edit` never changes workspaces |
| `panopticon open <item>` | Opens the item's links in the browser |
| `panopticon defer <item> --summary <file or -> [--blocker <b>] [--pick-up <p>]` | Records an approved summary and sets the item aside |
| `panopticon done <item>` | Marks an item done, and ticks off its to-dos |
| `panopticon item todo <item> ls\|add <text>\|done <n>...` | Lists what the item still owes besides its PRs, numbered, adds a to-do, or ticks off the ones numbered |
| `panopticon item finish <item>` | Once you checked an item whose PRs ended: done when no to-do is open, otherwise asks the user |
| `panopticon resume <item> [--group <g>]` | Creates a workspace seeded with a deferred item's summary, and opens its links |
| `panopticon start <item> --prompt <file or -> [--group <g>]` | Creates a workspace for an active item, starting from the prompt given, and opens its links |

A work item is the record of one piece of the user's work: its links, its workspaces, its state, and, once deferred, a summary. Workspaces and tabs are views of it that can be closed and opened again. When the user asks what they're working on, start from `items --json`, not from `ls`.

Deferring is where you do the work the CLI never does. When the user wants to set an item aside:

1. Read the transcripts of its workspaces.
2. Draft a summary: the task, what was found, what blocks it, and when to pick it up.
3. Show it to the user, and change it until they approve it.
4. Only then call `defer`, passing the summary on stdin with a quoted heredoc, and the blocker and pick-up with `--blocker` and `--pick-up`.

A deferred item's workspaces may then be archived, or deleted with the user's yes. Its summary is what lasts, so never defer without one the user approved.

To begin new work, make the item with `item new <title> --group <g>`, which prints its id, then give it a workspace with `start <id> --prompt -`, passing the starting prompt on stdin with a quoted heredoc. Never defer and resume an item just to create a workspace.

## To-dos

A to-do is something an item still owes besides its PRs: a setting to turn on after the merge, a config to change, something to do outside the repo, a follow-up the user asked for once the PR lands. It keeps the item from being marked done when its PRs end.

Record one with `item todo <item> add <text>` as soon as you hear it, from the user or in a worker's words, such as last words saying "once this merges, flip the flag". Don't ask first: a to-do only keeps an item open, and the user sees it when the item is almost done. Name the step plainly, in a line, so the user knows what to do without reading anything else. When the user or a worker says one is done, tick it off with `item todo <item> done <n>`, after `item todo <item> ls` for the numbers. Don't record what the PRs themselves will do, or work that belongs to another item.

## Items whose PRs ended

With `[triage] finish_items` on, a tick handles every active item whose PR links are all merged or closed:

- With open to-dos, it opens an `item-almost-done` decision: "item X is almost done; still missing: ...". Yes runs `done`, after the user says they did what's missing. No leaves it active, and the item is marked done by itself once its last to-do is ticked off.
- A review's item is marked done without a word.
- Any other item reaches you as `item-prs-ended`, and `items --due` lists it as `prs-ended` until you check it. Check it without asking the user, then run `item finish`.

To check an item:

1. Run `item show <item>` for its to-dos, summary and workspaces.
2. Read the conversations of its workspaces that are running, with `panopticon read`. Never wake one for this: most have stopped by the time their PRs end, and the room is for work. For the rest, use the summary, and what you heard about the item in this session.
3. Look for anything the item still owes outside its PRs that isn't a to-do yet: a step the user said must follow the merge, or one a worker said is left for the user. Record each with `item todo add`. Work that was done, or dropped, is no to-do.
4. Run `item finish <item>`. With no open to-do, it marks the item done, and the `item-done` event that follows is what you tell the user. Otherwise it opens the `item-almost-done` decision, which you name as under "Decisions" in the skill.

When nothing could be read, finish it anyway: asking about every item whose workspaces stopped is the noise this replaces, and what matters was recorded as a to-do when it was said. Tell the user each `item-done` in one line, with the item's title, and add "(its conversations couldn't be read)" when that was so. Send no notification for it.

## Deferred items coming back

A tick brings a deferred item back to the inbox when its pick-up date passes, or when every PR its blocker or pick-up names is merged or closed. The item stays deferred until the user resumes it, marks it done, or defers it again. `items --due` lists the deferred items that wait on the user, and `items --json` gives the same reason in `waiting`:

- `due` and `unblocked`: it came back, and panopticon opened an `item-due` decision about it: yes resumes it, and no leaves it deferred. It stays in the feed until the user answers, so name it only when it is new.
- `check-failed`: the last check couldn't read a PR it waits on.
- `by-hand`: no tick can check its pick-up or blocker, such as "when Mastra comes up again".

Ask about the `check-failed` and `by-hand` ones about once a week, not every session. Keep the date you last asked in `~/.local/state/panopticon-skill/due-asked-on`, and ask once it is seven days old or missing. For each one, give its title, blocker and pick-up, and open a decision:

```sh
panopticon ask --about <item id> --lane work --kind resume \
  --question "Resume <title>?" \
  --yes "a new workspace starts from its summary: panopticon resume <item id>" \
  --no "it stays deferred, and you're asked again in a week"
```

Marking it done instead is a choice the user can name in words.

`done` and `resume` change the item's state, and `resume` and `start` create a workspace. `defer` and `done` also close the Chrome tabs of the item's specific links, unless given `--keep-tabs`. Run them only when the user asks, for the item they named. `item finish` is the exception: run it after checking an item whose PRs ended, as above. It closes no tabs. `item migrate` writes only with `--apply`, and needs the user's yes for that.
