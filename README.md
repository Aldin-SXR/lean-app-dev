# lean-app-dev

A Claude Code skill for building app features with fewer bugs and less token spend. It works in small slices, proves each one with real checks, and pays for one independent review instead of long conversations or teams of agents.

Evidence gathered 25 December 2026. Claude does not load this README when the skill runs, so its length costs no tokens.

## Install

```bash
# For all your projects
git clone https://github.com/Aldin-SXR/lean-app-dev.git ~/.claude/skills/lean-app-dev

# Or for one project, run from its root and commit the folder
git clone https://github.com/Aldin-SXR/lean-app-dev.git .claude/skills/lean-app-dev
rm -rf .claude/skills/lean-app-dev/.git
```

If it does not appear, run `/reload-skills`. Install paths and that command come from the [Claude Code skills docs][S15].

## Use

```text
/lean-app-dev add password reset by email
```

Claude can also load it by itself when you ask for a feature, a non-trivial fix, or help cutting token use.

| File | Purpose |
| --- | --- |
| `SKILL.md` | The workflow |
| `references/reviewer.md` | Prompt for the independent reviewer |
| `references/setup.md` | Optional `CLAUDE.md`, Stop hook and reviewer agent for a repo |
| `scripts/run-check.sh` | Runs a command, prints a short tail, keeps the full log and exit code |

## Evidence

Each `[C…]` tag in the skill points to a row here. Strength is our own rating of how well the evidence supports the rule for ordinary app work.

### C1. Use one fresh reviewer, not self-review

- Seventeen verification designs were compared across seven coding models. Independent critics gained 5.9 to 9.5 points on Terminal-Bench and 3.9 to 6.6 on SWE-bench Verified, at 1.00 to 1.25 times baseline cost. [S1]
- Critics that saw the changes beat critics that read the full transcript, which cost 29 to 43% more. The authors advise against self-checking at completion. [S1]
- Four critics at once scored 65.8% against 66.1% for four rounds, at about 19% lower total cost. [S1]
- Claude Code's docs also say a fresh reviewer helps because it has not seen the reasoning, while handing the same task to a subagent does not improve the answer. [S12]

**Strength: good.** Limits: about 30 tasks per benchmark, and results varied by model.

### C2. Run checks after edits

- Reminders during the run gained 3.1 to 5.4 points on Terminal-Bench and between -0.3 and +3.6 on SWE-bench Verified, with 7 to 25% fewer output tokens. The authors recommend triggering them after code edits. [S1]
- Claude Code's docs recommend giving Claude a check that returns pass or fail. [S12]

**Strength: good.** The study tested reminders to verify, not this skill's exact wording.

### C3. Keep slices small and test features together

- SpecBench measures the gap between tests an agent can see and hidden tests that combine the same features. Every frontier agent nearly maxed out the visible tests, and gaps remained. [S2]
- The gap grew by about 28 points per tenfold increase in code size. That is the 90th percentile; the average trend was about 23 points, and code size explained only about a quarter of the variation. [S2]
- One SQL project scored 100% on visible tests and 35% on hidden ones because features were built separately. [S2]

**Strength: moderate.** The problem is measured, but the remedy is our inference. Adding combined tests to the visible suite helped one project and hurt another, so the skill has the reviewer think up combined cases afterwards. Tasks were systems programs, not typical apps.

### C4. Ask for evidence, not claims

- On harder apps, single agents sometimes reported passing tests for features that were never built. [S3]
- Claude Code's docs recommend asking for the command and its output, or a screenshot. [S12]

**Strength: moderate.** The first point is an observation, not a measured rate.

### C5. Default to one agent

- Across 50 web apps built from specs, teams cost 1.8 to 5.1 times as much as one agent. One of four comparisons showed a significant gain, of 7.3 points. [S3]
- Across 354 tasks, allowing parallel subagents used 1.41 to 3.31 times the tokens. Claude Code fell from 83% to 59% on short, bounded fixes but rose from 7.1% to 21.4% on one long-horizon benchmark. [S4]
- That study recommends parallel agents for hard work with independent parts, with an owner per part, isolated workspaces and a check of the combined result. [S4]
- When pull requests from two different agent products overlapped in time, 41.7% of pairs had merge conflicts, against 19.8% for the same product. [S5]

**Strength: good.** Several studies agree. Most ran each setup once.

### C6. Confirm AI review comments before acting

- Developers rejected 56.3% of 31,073 CodeRabbit comments that drew a reply. False positives were 43.3% of rejections. [S6]
- Claude Code's docs warn that a reviewer asked to find problems will always find something, and suggest telling it to skip style. [S12]

**Strength: good.** One tool, open-source projects, and only comments that got a reply. Acceptance improved over the period.

### C7. Protect the prompt cache

- In one replayed 40-step session, a timestamp at the top of the prompt raised the cost from $0.084 to $0.658. Capping large tool outputs once, on arrival, was the cheapest setup at $0.054. [S7]
- Claude Code manages caching itself, but switching models mid-session re-reads the whole conversation uncached. The docs suggest choosing model and effort at the start and compacting at natural breaks. [S13]
- The docs recommend `/clear` between unrelated tasks. [S14]

**Strength: good.** The replay used one synthetic session on one non-Claude model.

### C8. Judge cost, not token counts

- The most aggressive compression setup cut tool-output tokens by 38.4% but raised billed cost by 6.8%. Cache traffic was about 80% of the bill. [S8]
- With cached input at a tenth of the normal price, removing old observations raised cost by 38 to 116%. Adding retrieved code raised it by 33 to 42%, with no measurable improvement in solved tasks. [S9]
- Without a cache discount, removing old observations saved 19 to 36%. [S9]
- The first study recommends measuring cost per successful result. [S8]

**Strength: good** where cached input is heavily discounted. It reverses where it is not.

### C9. Strong planner, cheaper workers

- Cursor rebuilt SQLite in Rust with several model mixes. All eventually passed the full test suite, and totals ran from $1,339 with a strong planner and cheaper workers to $10,565 with one frontier model in both roles. [S10]
- Claude Code's docs suggest Haiku for simple subagent jobs and Sonnet for lighter, well-scoped work. [S14]

**Strength: moderate.** Cursor sells the cheaper worker model, and it is a single task with an unusually complete test suite.

### C10. Keep instructions short and enforce the important ones

- Generated context files raised cost by 20 to 23% on average. Success changed by -0.5 to -2 points, which was not statistically significant. [S11]
- Files written by developers raised success by about 2.4 points, also not significant, and cost by up to 19%. Overviews did not get agents to the right files meaningfully sooner. [S11]
- In 5,000+ runs, every rule that helped by itself was a prohibition, and every rule that hurt was a positive instruction. Random rules helped as much as expert ones. [S16]
- Claude Code's docs advise under 200 lines, and hooks for rules with no exceptions. [S12]

**Strength: moderate.** S16 covers one agent, one model and one benchmark. S11 covers Python only. That S16 found random rules useful suggests wording matters less than expected.

### C11. Scan for security problems

- Veracode reports an average security pass rate of 56% across more than 100 models, barely changed from 55% in its first report, when no security guidance was given. [S17]

**Strength: moderate.** Veracode sells security testing. The rate is for generated test tasks, not flaws reaching production.

### C12. Plan first, and stop after two failures

- Claude Code's docs recommend plan mode for complex tasks to avoid expensive rework. [S14]
- They also recommend `/clear` and a better prompt after two failed corrections, since a third adds to a conversation holding two failures. [S12]

**Strength: vendor guidance.** We found no controlled test of either rule.

### C13. Protect human attention for risky changes

- At one company, pull requests rose 3.1 times while reviewers rose 1.5 times. The share with a human-written review comment fell from about 39% to 21%. Merge rate stayed flat and the revert share fell slightly. [S18]
- Faros reported incidents per pull request up 242.7% in April 2026, comparing low and high AI adoption. [S19]
- Its September report, covering teams already at high adoption, found a 14.5% rise in incidents per pull request, 125.4% more monthly incidents and 76.3% more unreviewed merges. [S20]

**Strength: moderate.** All correlational. Faros sells the platform behind its data. The two Faros reports measure different periods, so 242.7% should not be quoted as the current trend.

### C14. Run relevant tests, not everything, every time

- Anthropic says agents verify their work better when given a specific, valid set of tests. It selects tests per change after CI jobs grew 25 times in six months. [S21]

**Strength: vendor experience.** It describes a very large codebase.

## Where each rule comes from

| Rule in the skill | Basis |
| --- | --- |
| Small slices | C3, plus our judgment on size |
| Written spec with acceptance criteria | Our judgment, supported by the spec-based review in C1. We found no controlled study showing that spec-driven work beats plain agent use |
| Reproduce a bug with a failing test first | Long-standing engineering practice; not tested in these sources |
| Plan before editing | C12 |
| Checks after edits, full suite at the end | C2 and C14 |
| Capped command output | C7 |
| Never weaken a test; ask before adding dependencies or widening scope | Our judgment, phrased as prohibitions because of C10 |
| Use the feature and show evidence | C4 |
| One fresh reviewer with spec and changes only | C1 |
| Reviewer invents combined-feature cases | Our inference from C3 |
| Confirm findings, ignore style | C6 |
| Usually one review round | C1 for value per cost, plus our judgment |
| 2-4 parallel reviewers for high risk | C1 tested four; giving each a different focus is our judgment |
| Security scan for high-risk changes | C11 |
| Human approval for high-risk changes | C13, plus our judgment |
| Light, Standard and High levels | Our judgment |
| Turn escaped bugs into checks | C10, plus our judgment |
| Stop after two failures | C12 |
| One task per session, fixed model, compaction at breaks | C7 |
| Avoid context compressors, measure accepted changes | C8 |
| One builder by default, conditions for teams | C5 |
| Cheaper models for well-specified parts | C9 |

## What is not proven

- **The workflow as a whole has not been tested.** It combines rules that were tested separately.
- **This skill has not been benchmarked** against plain Claude Code. Try it on a few similar tasks and compare cost per accepted change and bugs found later.
- Most papers here are preprints, and many use benchmarks that fix existing code rather than build apps.
- Vendor sources are marked below. Treat their numbers with extra care.
- Prices, models and commands change quickly. Recheck the docs links before relying on details.

## Sources

"Read" says how much was used. Longer papers were read through an automated page reader, so check the original before quoting a figure.

| ID | Source | Date | Type | Read |
| --- | --- | --- | --- | --- |
| S1 | [Rethinking Verification in Agent Harnesses][S1] | Oct 2026 | Preprint | First two-thirds |
| S2 | [SpecBench: Measuring Reward Hacking in Long-Horizon Coding Agents][S2] | May 2026 | Preprint | Paper |
| S3 | [Multi-agent app-building benchmark, Vals AI][S3] | Oct 2026 | Benchmark company | Page |
| S4 | [Concurrent subagents in coding agents, arXiv 2610.10263][S4] | Oct 2026 | Preprint | Paper |
| S5 | [Merge conflicts among agent-written pull requests, arXiv 2607.04697][S5] | Jul 2026 | Preprint | Abstract page |
| S6 | [Is Agentic Code Review Helpful?][S6] | Jul 2026 | Preprint | Paper |
| S7 | [How to Reduce Token Usage in AI Agents, OpenRouter][S7] | Dec 2026 | Vendor | Page |
| S8 | [Token Reduction Is Not Cost Reduction][S8] | Jul 2026, revised | Preprint | First part |
| S9 | [Context Has a Price][S9] | Nov 2026 | Preprint | Abstract |
| S10 | [Agent swarms and the new model economics, Cursor][S10] | Jul 2026 | Vendor | Page |
| S11 | [Evaluating AGENTS.md][S11] | Feb 2026 | Preprint and workshop paper | First two-thirds |
| S12 | [Best practices for Claude Code][S12] | Read Dec 2026 | Vendor docs | Relevant sections |
| S13 | [How Claude Code uses prompt caching][S13] | Read Dec 2026 | Vendor docs | Page |
| S14 | [Manage costs effectively, Claude Code][S14] | Read Dec 2026 | Vendor docs | Page |
| S15 | [Skills, Claude Code][S15] | Read Dec 2026 | Vendor docs | Most of page |
| S16 | [Guardrails Beat Guidance][S16] | Apr 2026, revised May | Preprint | Abstract |
| S17 | [2026 GenAI Code Security Report, Veracode][S17] | Jul 2026 | Vendor | Search excerpts of the report page, blog and press release |
| S18 | [AI adoption and code review at one company, arXiv 2607.01904][S18] | Jul 2026 | Preprint | Nearly all |
| S19 | [Acceleration Whiplash takeaways, Faros][S19] | Apr 2026 report | Vendor | Page |
| S20 | [The Speed Trap takeaways, Faros][S20] | Sep 2026 | Vendor | Page |
| S21 | [Agentic coding is straining CI, Anthropic][S21] | Sep 2026 | Vendor | Page |

S4, S5 and S18 are listed by topic and arXiv number, not by their exact titles.

[S1]: https://arxiv.org/pdf/2610.34577
[S2]: https://arxiv.org/pdf/2605.21384
[S3]: https://www.vals.ai/blogs/multi-agent-vibe-code-bench
[S4]: https://arxiv.org/pdf/2610.10263
[S5]: https://arxiv.org/abs/2607.04697
[S6]: https://arxiv.org/html/2607.03316v2
[S7]: https://openrouter.ai/blog/tutorials/reduce-token-usage-ai-agents/
[S8]: https://arxiv.org/html/2607.12161v5
[S9]: https://arxiv.org/abs/2611.22238
[S10]: https://cursor.com/blog/agent-swarm-model-economics
[S11]: https://arxiv.org/html/2602.11988
[S12]: https://code.claude.com/docs/en/best-practices.md
[S13]: https://code.claude.com/docs/en/prompt-caching.md
[S14]: https://code.claude.com/docs/en/costs
[S15]: https://code.claude.com/docs/en/skills
[S16]: https://arxiv.org/abs/2604.11088
[S17]: https://veracode.com/resources/analyst-reports/2026-genai-code-security-report
[S18]: https://arxiv.org/pdf/2607.01904
[S19]: https://www.faros.ai/blog/ai-acceleration-whiplash-takeaways
[S20]: https://www.faros.ai/blog/ai-speed-trap-takeaways
[S21]: https://claude.com/resources/articles/agentic-coding-is-straining-ci-heres-how-we-scaled-test-impact-analysis-at-anthropic
