# Setting up a repo

Offer these three pieces separately. Each is useful alone, and each file changes how the project behaves for everyone who works in it, so show the exact content and get a yes before writing. Merge into existing files; never overwrite them.

## 1. A short CLAUDE.md

Include only what cannot be worked out from the code: exact commands, traps, and mistakes already corrected twice. Skip the codebase overview. In testing, overviews did not get agents to the right files any faster and made runs more expensive [C10].

```markdown
# Commands
- Types and lint: <command>
- One test file: <command>
- Full suite, before finishing only: <command>

# Do not
- Do not edit, skip or weaken a test to make it pass.
- Do not say something works without showing the command output.
- Do not touch files outside the task.
- Do not add a dependency without asking.

# Traps
- <old pattern that is still in the code but must not be copied>
```

Replace every placeholder with a command you have run successfully in this repo. If the project already uses `AGENTS.md`, edit that instead; Claude Code reads it when there is no `CLAUDE.md`.

## 2. A check that blocks finishing

A Stop hook runs whenever Claude tries to end its turn. Exit code 2 sends it back to work with whatever was printed to stderr. Put this in `.claude/settings.json`, using the project's own fast check:

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          { "type": "command", "command": "npx tsc --noEmit 1>&2 || exit 2" }
        ]
      }
    ]
  }
}
```

Use a type check or lint that finishes in seconds, not the full suite, because it runs at the end of every turn. Run the command by hand first: if the repo already has errors, the hook will block every turn until they are fixed. Keep hooks for rules with no exceptions.

## 3. A reusable reviewer

Save as `.claude/agents/spec-reviewer.md`:

```markdown
---
name: spec-reviewer
description: Reviews a change against its spec without seeing how it was built. Use after implementing a feature and before merging.
tools: Read, Grep, Glob, Bash
---
You did not write this code. Compare the change with the spec you are given.
Use Bash only to read the diff and run tests. Do not edit project files.
Report only unmet requirements, and defects you can show with a failing
command or exact steps. Say which findings you confirmed by running them.
Skip style. If you find nothing, say so and list what you checked.
```

Remove `Bash` from `tools` to make it strictly unable to change files. It then cannot run git or tests, so pass it the list of changed files.
