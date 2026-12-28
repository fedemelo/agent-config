# agent-config

My skills and hooks for Claude Code and Codex.

Some perks:
- The skills are meant to save *humans* time (and agents tokens). They work for Claude Code and Codex.
- This does not touch/conflict with your own setup. To install/update, on a new machine or on an older version of this repo, just tell an agent to follow for the wire-up skill (or run `./install.sh`)
- Useful stuff: 
    - Some skills call fast [git-tools](https://github.com/fedemelo/git-tools) commands instead of `gh` ones
    - The skills are symlinked so editing them in the cloned repo edits them live
    - Some skills can only be used with explicit invocation (i.e., no agent can decide to use them, only a human)
    - Skills know to act differently on different environments (e.g., a local machine vs a short-lived container)
    - Hooks block commands such as `git commit` until the `commit` skill is loaded

The installed settings pre-approve no commands, so in auto mode the classifier still reviews every command.

If you're working with a model without a harness, use `make <skill>` to copy a skill (and any info it depends on) to the clipboard to use it as a prompt:
```sh
make local-review   # Copied to clipboard: local-review, pr-target, comment-hygiene, plain-english
make list           # the skills you can copy
```

## Skills

Skills marked \* only start when you type them (`/name` in Claude Code, `$name` in Codex), not automatically.

- [wire-up](skills/wire-up/SKILL.md)\*: brings any environment's setup up to date.
- [local-review](skills/local-review/SKILL.md): an in-session PR or code review. Never posts to the PR. E.g. prompt:, `local-review https://github.com/org/repo/pull/1067`
- [stage-review](skills/stage-review/SKILL.md)\*: puts a local review's comments on the PR as a pending review, each on its line, for you to edit and submit in GitHub. `rewrite` rewords them in place, and `update` brings it in line with new commits and others' comments since it was staged.
- [address-review](skills/address-review/SKILL.md)\*: takes a review, checks whether comments hold, fixes the real comments and drafts in-session replies to the rest, and pushes the fixes it is sure of. It never posts to the PR.
- [respond-to-review](skills/respond-to-review/SKILL.md)\*: addresses the feedback on your PR, then posts every reply at once and turns the PR into a draft, so you revise the replies before anyone reads them. panopticon sends it to the workspace that opened the PR.
- [fix-pr](skills/fix-pr/SKILL.md)\*: makes your PR mergeable again: resolves conflicts with its base, fixes the CI failures that are its own, and brings in the base once the base fixed one. Merges the base in, or rebases and restacks in a stack of PRs. panopticon sends it to the PR's workspace.
- [pr-from-review](skills/pr-from-review/SKILL.md)\*: turns a review comment into a draft PR stacked on the reviewed branch, built by a separate agent. Works on your PRs and on other people's.
- [review-rounds](skills/review-rounds/SKILL.md)\*: up to three local-review then adress-review rounds, each by a fresh agent.
- [learn-from-edits](skills/learn-from-edits/SKILL.md)\*: reads how you edited Claude's drafted review comments and replies before posting them, and changes the skills that drafted them to match. panopticon says when enough edits wait.
- [land](skills/land/SKILL.md)\*: ships your commits through a disposable PR that merges itself.
- [open-pr](skills/open-pr/SKILL.md)\*: branches off the latest default branch, commits, assigns you and writes a strict description.
- [todo](skills/todo/SKILL.md)\*: files a GitHub issue assigned to you.
- [panopticon](skills/panopticon/SKILL.md)\*: a session to watch your Dev Spaces agents from, through the `panopticon` CLI. It says what each finished or is stuck on, passes your prompts on, and brings idle ones back to you. Run `/panopticon reviews` in one tab for the PRs you review, and `/panopticon` in another for the rest of your work.
- [commit](skills/commit/SKILL.md): one commit per file, a terse message, no AI attribution.
- [fact-check-my-review](skills/fact-check-my-review/SKILL.md): checks that a PR review you posted is true, its fixes work and its severity fits.
- [discussion-audit](skills/discussion-audit/SKILL.md): checks your posted replies against the PR code and finds if you forgot to address something.
- [work-summary](skills/work-summary/SKILL.md): recaps your PRs since a date, split into open, merged and closed.
- [dictation-vocab](skills/dictation-vocab/SKILL.md): finds words your local Whisper dictation gets wrong in its log, proves each fix on the saved audio, and updates the word list.
- [are-we-done](skills/are-we-done/SKILL.md): says whether you can close the session and forget it, or what you'd lose or still have to do first. Changes nothing, except to clean up the session's trash when that's all that's left.
- [memory-check](skills/memory-check/SKILL.md): when your Mac runs out of memory, finds which apps are using it and says what to close or restart. Changes nothing.
- [rust-best-practices](skills/rust-best-practices/SKILL.md), [rust-review](skills/rust-review/SKILL.md), [rust-port](skills/rust-port/SKILL.md): write, review and port Rust. Taken from [BeautifulRust](https://github.com/morganlinton/BeautifulRust) by Morgan Linton under the MIT license (see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)) and changed since.
- [grill-with-docs](skills/grill-with-docs/SKILL.md)\*, [grilling](skills/grilling/SKILL.md), [domain-modeling](skills/domain-modeling/SKILL.md): interview you round by round to sharpen a plan, and keep the project's glossary and ADRs as you go. Taken from [mattpocock/skills](https://github.com/mattpocock/skills) by Matt Pocock under the MIT license (see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)) and changed since.
- Shared standards the others follow: [environment](skills/environment/SKILL.md), [side-session](skills/side-session/SKILL.md), [pr-target](skills/pr-target/SKILL.md), [comment-hygiene](skills/comment-hygiene/SKILL.md), [pr-description](skills/pr-description/SKILL.md), [plain-english](skills/plain-english/SKILL.md).

