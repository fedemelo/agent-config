---
name: fix-pr
description: Makes one of your PRs mergeable again. Resolves conflicts with its base, fixes the failing checks that are the PR's own fault, brings in the base when the base has since fixed a failure, and leaves the PR alone while the base is still broken. Merges the base in, except in a stack of PRs, where it rebases and restacks the PRs above. Takes the PR's URL or number, defaulting to the current branch's PR, and `--before-review` when the user hasn't seen the PR yet, which lets the fix change its logic and ask for another review.
disable-model-invocation: true
audience: user
---

Make the user's PR mergeable: no conflicts with its base, and no failing check that the PR can fix.

Hard constraints, held above every other line here:

1. Never post to the PR: no comment, reply, review or reaction. Never change its draft state, its base, its reviewers or its title, and never merge or close it.
2. Never push to the base branch, and never force-push except as "Stacks" says. A force push is always `--force-with-lease`.
3. Never change a test or a check to make it pass when the code it tests is what's wrong, and never skip, disable or mark a check optional.
4. Keep the PR's change as it was agreed. By the time a PR is here, its fix was usually reviewed and approved, and its checks passed when it went up for review. Make it mergeable without changing what it does, and take no engineering decision of your own. Bringing in the base, resolving a conflict so both sides keep what they meant, and fixing a lint, type, formatting or test failure that follows from the agreed change are yours to do. New logic, a change in behavior, a tradeoff, or a file the PR never meant to touch beyond a mechanical follow-on such as a renamed import are the user's: change nothing for them and end with `needs your call`. With `--before-review`, "Before the user's review" loosens this.

This is usually started by panopticon, sent as a message to the workspace that works on the PR, while the user is elsewhere. Nobody is there to answer a question during the run. Whatever needs the user goes in your final message, which panopticon shows them.

## Before the user's review

panopticon passes `--before-review` when review rounds approved the PR and the user hasn't seen it yet: panopticon tells them only once the PR's checks pass. Nothing is agreed with a person yet, so a fix may change the PR's logic, as long as the PR still does what it set out to do. The change is reviewed again instead of going to the user.

- Fix a failure even when the fix changes behavior, such as a test that caught a real bug in the change, or code the base changed under it. Keep the change as small as the failure allows, and stay within the PR's purpose.
- Then judge whether review rounds should see it again. A fix a reviewer of the PR would want to read, such as changed logic, a new branch, a different approach or a new tradeoff, needs another review: end with `fixed, review again`. A mechanical fix, as the rules above allow without this flag, doesn't: end with `fixed`. panopticon starts the rounds again in this workspace on `fixed, review again`, and tells the user only once they approve and the checks pass.
- What still isn't yours: a fix that changes what the PR is for, drops part of it, or picks between options only the user can weigh. End with `needs your call`, as without the flag.

## Which PR

Load the [[pr-target]] skill and resolve it by that rule. Then read it:

```sh
gh pr view <pr> --json url,number,state,isDraft,headRefName,headRefOid,baseRefName,mergeable,statusCheckRollup,isCrossRepository
gh repo view --json defaultBranchRef --jq .defaultBranchRef.name
```

Stop and say why if the PR isn't open, or its head lives in a fork, which can't be pushed to. Check out the head branch if the repo is on another one and the tree is clean, with `gh pr checkout <pr>`. Stop if the tree isn't clean: uncommitted work is the session's, and fixing the PR on top of it would mix the two. Then `git fetch origin` and make the local branch match the PR's `headRefOid`. A local branch ahead of the remote has unpushed work: stop and report it rather than push it unasked.

`mergeable` can read `UNKNOWN` while GitHub works it out. Read it again after a few seconds, up to a minute.

## Is it a stack

The PR is in a stack when its base isn't the default branch, or another open PR uses its head as its base:

```sh
gh pr list --state open --base <headRefName> --json number,headRefName,url
```

The PRs that list returns, and in turn the ones based on each of them, are the PRs above it. Keep their numbers and heads: a rebase of this PR leaves them to restack.

## Bringing in the base

The PR needs its base when it conflicts with it, or when a failing check was fixed on the base after the PR branched (see "Failing checks").

- Not in a stack: `git merge origin/<base>`. Resolve each conflict so both sides keep what they meant: read the base's commits that touched the file and the PR's own change before choosing. Commit the merge with its default message.
- In a stack: `git rebase origin/<base>`, resolving each commit's conflicts the same way. A merge would put the base's commits into this branch's history, and every PR above would then show them as its own changes.

A conflict whose resolution needs a decision only the user can take, such as two features that can't both work as written, isn't guessed at. Abort with `git merge --abort` or `git rebase --abort`, so the branch is as it was, and put the conflict in your final message with the files and what each side wants.

After resolving, build and run the tests that cover the files that conflicted, where the repo lets you. A resolution that compiles but breaks behavior is worse than the conflict.

## Failing checks

Do this after any merge or rebase, on the checks of the PR's head. Skip it when every check passes or still runs. For each failing check, read why it failed:

```sh
gh run view <run id> --log-failed
```

The run id is in the check's link. A commit status from another service has only its link: open what it gives, or judge it from its name and the PR's change.

Then compare with the base. Read the same check on the base's newest commit, and on the commit the PR branched from (`git merge-base origin/<base> HEAD`):

```sh
gh api repos/<owner>/<repo>/commits/<sha>/check-runs --jq '.check_runs[] | [.name, .conclusion] | @tsv'
```

Each failure is one of five:

1. The PR's own fault: it fails on the PR and its log points at code the PR changed, or at a test the change should have updated. Fix it, run the failing test locally where you can, and commit by following the commit skill.
2. The base was broken and is fixed now: it fails where the PR branched and passes on the base's newest commit. Bring in the base, as above. That alone is the fix.
3. The base is still broken: it fails on the base's newest commit too, for the same reason. Change nothing for it. The user hears it from your final message, and panopticon sends the PR again once the base passes.
4. Flaky or the runner's fault: a timeout, a network error, a runner that died, or a test that fails with nothing the PR or the base changed. panopticon already ran the failed jobs of this head again once before sending the PR, so a check that still fails the same way isn't a one-off. Run it again once with `gh run rerun <run id> --failed` only when its log shows it wasn't run again. A workspace's token is often refused a rerun with 403: don't look for another way in. Change nothing for it, and end with `couldn't fix`, naming the check and why it looks flaky, so the user can rerun it or fix the test.
5. Waiting on people: a check that fails because the PR lacks an approval, a review, a label or a sign-off, such as a review gate. No change to the code passes it. Change nothing for it, and don't rerun it. Say in your final message what it waits for.

A failure you can't place in one of these is reported with what its log says, and left alone.

## Pushing

Check that the tests you ran pass. Then:

- Not in a stack: `git push`. A plain push is enough after a merge or a fix commit.
- In a stack: `git push --force-with-lease` once this PR was rebased, then restack.

To restack, take each PR above it in order, lowest first. For each one, check out its head, rebase the commits that are its own onto the new head of the PR below it, and push with `--force-with-lease`:

```sh
git rebase --onto <new head of the PR below> <old head of the PR below> <its branch>
```

The old head is the one you kept before rebasing. A restack that conflicts is resolved the same way, or aborted and reported when the conflict needs the user. Leave every branch you restacked checked out as it was, and come back to the PR's own branch at the end. Another workspace may hold a PR above: its local branch no longer matches after the force push, so say which PRs you restacked.

Confirm the push landed: `git rev-parse HEAD` matches `gh pr view <pr> --json headRefOid` for the PR and for each PR you restacked.

## Final message

panopticon reads the first line of this message without an LLM, so it must open with exactly one of these, followed by a colon and a short summary on the same line:

- `Outcome: fixed`: you pushed what the PR needed, as in "Outcome: fixed #<n>: merged main and fixed the lint error" or "Outcome: fixed #<n>: rebased onto #<m> and restacked #<k>". Use it too when nothing needed fixing.
- `Outcome: fixed, review again`: only with `--before-review`, you pushed a fix that changed the PR's logic enough that review rounds should see it, as in "Outcome: fixed, review again #<n>: the retry now backs off, since the test caught it retrying forever". Say what changed in the logic and why.
- `Outcome: waits on base`: every failure left also fails on the base, as in "Outcome: waits on base: `<check>` fails on main too". panopticon sends the PR again once the base passes.
- `Outcome: needs your call`: what's left needs a decision of the user's under constraint 4, or a conflict whose sides can't both hold. Say what the decision is in the summary.
- `Outcome: couldn't fix`: anything else that stopped you, such as a flaky check you couldn't rerun, unpushed work, or a push that failed.

Any other opening, or none, counts as `couldn't fix`. Every ending but the first three alerts the user at once, so never use `needs your call` or `couldn't fix` for something you fixed. Then, each in a line or two:

- The commits pushed, by short hash and subject, and any force push with the PRs it touched.
- Each failing check, which of the four it was, and what you did about it.
- Each conflict or failure left for the user, with what each side wants or what the log says.
- Anything that went wrong in pushing.
