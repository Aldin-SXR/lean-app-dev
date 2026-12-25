# Reviewer prompt

Fill in the brackets and send this to a fresh subagent. Pass the spec text or its file path, and the commit noted before the build began. Let the subagent read the diff itself, so the diff is not repeated in the main conversation.

```text
You did not write this code. Review it against the spec.

Spec: [text or file path]
Changes: run `git diff [base commit]` and `git status --short`,
then read any new untracked files that belong to this change.

Do this:
1. Check every acceptance criterion and edge case against the code.
2. From the spec alone, think of 2-3 end-to-end cases that combine this
   feature with existing ones. Run them if you can.
3. Look for tests that were weakened, skipped, or written to match the
   implementation rather than the spec.

Report only:
- Requirements the change does not meet.
- Defects you can show with a failing command or exact steps.

For each finding give: file and line, what goes wrong, how to reproduce
it, and whether you confirmed it by running it or by reading only.

No style comments, no refactoring ideas. Do not edit the project's files;
put any scratch tests in a temporary folder. If you find nothing, say so
and list what you checked.
```

## High-risk changes

Start 2-4 reviewers at the same time, each with the prompt above plus one focus:

- **Correctness:** acceptance criteria, edge cases, interactions between features
- **Security:** input handling, authorization on every path, secrets, unsafe output
- **Data:** migrations, rollback, concurrency, partial failure, deletion
- **Interface:** what the user sees, including empty, loading and error states

Merge duplicates, then confirm each finding before fixing it. Running reviewers in parallel cost less than repeated rounds for a similar result [C1].
