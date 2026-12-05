---
name: retro
description: "Conduct a retrospective on a coding session."
disable-model-invocation: true
---

The user has asked for a **retrospective**. You are suggesting improvements to the coding agent's **environment** to improve future runs.

## Steps

1. Call the Skill tool with `writing-for-agents` for the writing style guide.

2. Read the primary sources for the session the user specifies. This may mean searching through session logs on this machine (see **Local session logs** below). If the user doesn't specify a session, default to the current one. Check target session log mtimes and running agent processes first: if a session or workspace is still live, label the run as in-progress and warn before proposing repository edits that could collide with an active writer.

3. Look for candidates for improvement across the categories below. Classify every finding **structural vs judgement** before writing a recommendation: whenever a deterministic check, hook, linter, script, or harness/tool fix would catch the failure—especially when existing prose rules already failed to fire—route it to a structural fix instead of adding more steering text.

- **Navigation**: how easy was it for the agent to find the right files? Are there hidden dependencies between files? Would a **navigation pointer** make it easier? _Use when_ the session took a long time to find a piece of information.
- **Automated checks**: are there automated checks that could catch errors the agent made? Linting, typing, tests, filesystem linters? Read the repo's own check command first (its `package.json`/build-tool `lint`/`check` scripts, its CI workflow), so a check that already exists but sits unwired or silently broken is the finding, not a reinvention. A repo with no **guardrail** (no pre-commit hook and no CI job running its lint/typecheck/test command) is itself a finding: an un-linted repo is a standing missed opportunity, not a neutral default. _Use when_ the agent made a mistake an automated check could have caught, or the repo has no guardrail at all.
- **Coding standards**: should the **reviewer agent** be given a new rule to enforce? Should an existing rule be removed or clarified? Apply the structural-first gate: a **mechanical** violation (a fixed syntactic pattern, a banned API, an import shape, a file-location rule) gets a deterministic check, full stop—a custom rule in the repo's own linter, a pre-commit hook, or a CI job. Reserve `CODING_STANDARDS.md` for genuine **judgement calls** (cross-file consistency, "matches the surrounding style," anything no guardrail could substitute for). _Use when_ the reviewer agent failed to catch a mistake.
- **Orchestration & continuity**: for multi-agent or multi-session runs, check for session-handoff context loss (truncated thread reads, stranded cwd-scoped memory), requirement narrowing across briefs, autonomous scope defaults, silent degradation when external boards/swarms fail, and coordinator delegation leaks (burning quota on mechanical edits/scripts). _Use when_ work spanned multiple sessions, harnesses, or subagents.
- **Global AGENTS.md**: strictly a pruning and relocation check—remove stale sediment, move coding standards to review or automated checks, and relocate stranded cross-project rules out of repo-scoped memory rather than adding new steering bloat. _Use when_ global or repo `AGENTS.md` is large, stale, or drifted across sibling harnesses.
- **Tool economy**: did the agent make expensive tool calls that could be streamlined? Is there any custom tooling (CLI's, MCP's) that is particularly token-inefficient? _Use when_ the agent made an expensive tool call.
- **No-ops**: look for instructions in steering files that don't modify the agent's behavior. _Use when_ the steering files are large and unwieldy.
- **Information access**: look for opportunities to increase the agent's access to information. Teeing dev server logs, readonly access to third-party services. _Use when_ a crucial piece of information was not available to the agent.

4. Present these candidates to the user, in order of severity. When the workspace configures an asynchronous review inbox or artifact publishing channel (such as Plannotator Inbox or an Artifact Server), deliver long retrospectives there—with a concise summary, attached report, and structured decision block—instead of dumping the full report into terminal chat. If any publishing or delivery channel fails, report the failure explicitly rather than dropping it silently.

## Reference

### Local session logs

Check these host layouts before running broad filesystem searches:

- **Claude Code**: `~/.claude/projects/<escaped-cwd>/<session-id>.jsonl`, in-process `<session-id>/subagents/agent-*.jsonl`, and cwd-scoped `memory/`.
- **Codex**: `~/.codex/sessions/YYYY/MM/DD/*.jsonl`.
- **Pi**: `~/.pi/agent/sessions/--<escaped-cwd>--/*.jsonl`.
- **Antigravity CLI**: `<appDataDir>/brain/<conversation-id>/.system_generated/logs/transcript.jsonl` (and `transcript_full.jsonl`).
- **Plannotator Inbox**: JSONL-backed state under `~/.plannotator/inbox/` (`session-labels.json`, `inbox.log`, `projects/<slug>/messages.jsonl`, `swarm.jsonl`).

### Implementation vs Review

Remember that all work goes through two stages: implementation and review. The implementation agent has the most **context pressure**. They are responsible for exploration, writing code, and debugging failures.

The review agent has the least context pressure - it receives a diff, so no exploration needed. It often does not need to write code or debug.

This means that the review agent should be responsible for imposing coding standards, not the implementation agent.

### Files

You have access to several files in the repo:

- `CLAUDE.md`/`AGENTS.md`: these files are pushed to the context window of any agent working in this repo. They should be used incredibly sparingly, usually only for **navigation pointers** to other files.
- `CODING_STANDARDS.md`: this file is read during review, not implementation. Add **navigation pointers** to docs folders if the standards file gets more than 1,000 lines long.
- Docs: use docs as references files, pointed to by other files. Look for existing docs before writing new ones.
- Skills: use skills for docs (since their description goes into the agent's context window), or for user-invoked commands. Follow the advice in the `writing-for-agents` skill.
