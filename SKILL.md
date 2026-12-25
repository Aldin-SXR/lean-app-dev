---
name: lean-app-dev
description: Build or change app features with fewer bugs and less token spend, using small slices, real checks, one independent reviewer and tight cost control. Use when the user asks to build an app or feature, fix a non-trivial bug, plan agentic development, set up a repo for Claude Code, reduce bugs in AI-written code, or cut token usage. Skip it for one-line edits and questions about code.
---

# Lean app development

Ship one small, verified slice at a time. Spend tokens on checks that can fail, not on longer conversations or more agents. Tags such as [C1] point to the evidence in `README.md`; open that file only if the user asks why.

## Choose the level first

Match the effort to the damage a bug could do. If unsure, go one level up.

| Level | Typical change | What to do |
| --- | --- | --- |
| Light | Copy, styling, a small obvious fix | Edit, run the relevant checks, show the result. Skip the spec and the reviewer. |
| Standard | A normal feature or bug fix | The full loop below with one reviewer. |
| High | Login, payments, permissions, personal data, migrations, deletion | The full loop, 2-4 reviewers at once with different focuses, a security scan [C11], and a person's approval before merge [C13]. |

## The loop

### 1. Slice

Pick one behavior a user could notice, small enough to review in one sitting. If the request is bigger, list the slices in order, confirm the order with the user, and build the first. Problems from features interacting tend to grow with the codebase [C3].

### 2. Specify

Write the spec before any code, in about a page or less:

- Behavior, as checkable acceptance criteria
- Edge cases and failure states
- Out of scope
- The exact commands or steps that will prove it works

Ask the user only about choices that change the build. Save the spec to a file if the work may span sessions, because the reviewer needs it too.

For a bug, reproduce it first with a failing test. Without that, there is no proof of a fix.

### 3. Plan

For Standard and High, explore read-only and propose the approach before editing. Correcting a plan is cheaper than redoing code [C12]. Read the files that matter instead of loading everything that might [C8]. Note the current commit (`git rev-parse HEAD`) so the reviewer can diff against it.

### 4. Build

- Work as a single agent [C5].
- After each meaningful edit, run the type check, lint and the tests for the code you touched [C2] [C14]. Save the full suite for the end.
- For commands with long output, use `scripts/run-check.sh` from this skill's folder: `bash <skill folder>/scripts/run-check.sh npm test`. It prints a short tail, saves the full log to a file and keeps the exit code. Capping output once, as it arrives, saves tokens without breaking the prompt cache [C7].
- Do not edit, skip or weaken a test to make it pass. If a test is wrong, say so and ask.
- Do not add dependencies or touch files outside the slice without asking.

### 5. Prove

Run the full suite, then use the feature the way a user would. For a screen, take a screenshot and look at it. Show the command and its output, or the screenshot. "All tests pass" with no output is not evidence, and agents do sometimes claim it for features that were never built [C4].

### 6. Review

Start one fresh subagent using the prompt in `references/reviewer.md`. Give it the spec and the base commit, never this conversation: reviewers that saw only the changes did better and cost less than those that read the transcript [C1].

Then handle what comes back:

- Confirm each finding before changing code. AI reviewers raise many false alarms [C6].
- Fix confirmed defects and unmet requirements. Drop style opinions.
- Rerun the checks after fixing. Do not send it for another review unless the fix was large or the level is High.

Do not replace this step by re-reading your own work. A fresh reviewer is what helps [C1].

### 7. Hand over

Report in a few lines: what changed, the evidence, what was not tested, and any risk. For High, stop and ask for approval. Commit only if the user asked for it.

When a bug escapes, turn it into a regression test, lint rule or hook. A check that runs beats a reminder that can be missed [C10].

## Stop rules

- **Two failed attempts at the same problem:** stop. Summarize what was tried, then suggest `/clear` and a sharper spec or a smaller slice. A third try re-sends both failures on every turn [C12].
- **The spec turns out to be wrong:** go back to step 2 instead of patching around it.
- **A check cannot run:** say so plainly. Never report the slice as verified.

## Keep the cost down

- One task per session. Suggest `/clear` between unrelated tasks, with a short handoff note if work continues [C7].
- Choose the model at the start. Switching mid-session re-reads the whole conversation uncached [C7].
- Compact at natural breaks, not mid-task [C7].
- Avoid tools that rewrite or compress earlier context to save tokens. With cheap cached input they can raise the bill [C8].
- Judge cost per accepted change, including failed attempts, not tokens per turn [C8]. `/usage` shows spend and cache hit rate.

## When to use several agents

Stay with one builder unless the work is large, splits into independent parts and has settled interfaces [C5]. If it qualifies, tell the user it will use more tokens and get a yes first. Then:

1. Agree the shared interfaces and give every part one owner.
2. Use a separate worktree per agent, so no two write the same files.
3. Keep the strong model for planning and use cheaper models for well-specified parts [C9].
4. Test the combined result, not just each part.

A subagent that only reads or reviews is fine at any time.

## Setting up a repo

If the user wants this enforced in a project, read `references/setup.md`. It has a short `CLAUDE.md` template, a check that blocks finishing while types fail, and a reusable reviewer. Show the changes before writing them.
