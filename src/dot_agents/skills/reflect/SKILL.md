---
name: reflect
description: Spawn three parallel review subagents over the active transcript, surface learnings, and route each to a concrete edit on an existing skill. Use when the user says reflect.
disable-model-invocation: true
---

# Reflect

Mine the current conversation for durable learnings, then route them into skill edits.

Invoke when the user says "reflect" or "/reflect". Skip when the conversation is trivial, off-topic, or already covered by an existing skill the parent followed correctly. One-offs are not learnings.

## 1. Locate the active transcript (and explicit targets)

Before fanning out, locate the active conversation's transcript using the log layout declared by the active harness's system prompt:

- **Antigravity CLI:** `<appDataDir>/brain/<conversation-id>/.system_generated/logs/transcript.jsonl` (consult `transcript_full.jsonl` when `truncated_fields` appears; opening user prompt sits in `content` on `type: "USER_INPUT"`).
- **Cursor:** the workspace's `agent-transcripts/` directory (`ls -t <agent-transcripts>/*.jsonl <agent-transcripts>/*/*.jsonl <agent-transcripts>/*/subagents/*.jsonl 2>/dev/null | head -10`), matching the opening user prompt in `message.content[0].text`. Do not glob across `~/.cursor/projects/*/`, which crosses workspace boundaries.
- **Other harnesses:** read the transcript path named by the host prompt, or pass a tight session digest when no transcript file exists.

When the user points `/reflect` at an explicit target—such as a referenced upstream incident/session or an operator-focused question ("what can I do next time")—include the referenced primary sources alongside the active transcript and keep operator-side actions separate from agent skill edits.

## 2. Spawn three reviewers in parallel

One message, three parallel subagent calls using the active harness's MCP-capable subagent primitive (`Task` with `subagent_type: generalPurpose` and `readonly: false` in Cursor; `invoke_subagent` with `TypeName: "self"` in Antigravity CLI). Reviewers need MCP access to look up tickets, chat threads, and traces referenced in the transcript; readonly modes strip MCPs.

Each reviewer and the synthesizer name a role line in the model-routing config (`~/.cursor/rules/pstack-models.mdc` or the host harness's equivalent) and a default. When the config or role line is present, set `model` accordingly (omitting `model` for `auto` or `inherit-parent`). If the host harness uses a fixed model enum (e.g., Antigravity's `inherit`/`pro`/`flash`) or the model-routing config is missing, pick the host's valid model option and **explicitly note the missing routing config / homogeneous fallback** in your summary instead of silently collapsing multi-model review. Pick each subagent's reasoning level and fast or standard speed for the job, per the Subagents section of the **poteto-mode** skill.

| Lens | Role line | Default `model` | Prompt template |
|---|---|---|---|
| Judgment | `reflect judgment, divergent, synthesizer` | `claude-opus-5-5-xhigh` | `references/judgment-reviewer.md` |
| Tooling | `reflect tooling` | `grok-4.7-xhigh-fast` | `references/tooling-reviewer.md` |
| Divergent | `reflect judgment, divergent, synthesizer` | `claude-opus-5-5-xhigh` | `references/divergent-reviewer.md` |

Pass each template verbatim, substituting the transcript path (and any referenced upstream source paths) or digest where marked. Reviewers return findings in their subagent response body.

## 3. Synthesize

One subagent call using the same MCP-capable primitive and `reflect judgment, divergent, synthesizer` model routing (default `claude-opus-5-5-xhigh`). It spot-verifies citations through MCP. Pass `references/synthesizer.md` verbatim, with each reviewer's full output inlined where marked. It returns an Accepted / Rejected / Backlog list.

## 4. Structural enforcement check

Move any Accepted item that a lint rule, script, metadata flag, or runtime check would enforce more reliably to Backlog. See the **encode-lessons-in-structure** principle skill.

## 5. Apply

Present the synthesizer's full Accepted / Rejected / Backlog output (plus a separate **Operator actions** section whenever the user asked what they can do next time) and wait for explicit approval before applying any Accepted edit. When the workspace configures an asynchronous review inbox (such as Plannotator Inbox), deliver the output and structured approval block there instead of assuming chat-only approval. The user picks the subset and may redirect routings. Skill changes affect every future agent. Do not auto-apply.

File each Backlog item to your team's devex or backlog tracker without waiting (or note explicitly if no tracker is connected). Only the Accepted list waits for approval.

Never edit a skill under `plugins/cache/`. Before approval, show its destination under the host's writable skill root (`~/.agents/skills/<skill>/`, `~/.cursor/skills/<skill>/`, or project `.cursor/skills/<skill>/`). After approval, copy the skill folder there and edit the copy. Never open a PR or push.

Follow each approved row's Routing exactly:

- Trivial existing-skill edit (a one-line bullet, a tightened sentence, a stale fact corrected): the parent does it directly.
- Substantive existing-skill edit (a new section, a new pattern table, more than ~10 lines): hand to the host's skill-authoring skill (`create-skill` or `skill-creator`) and run its draft / test / iterate loop.
- `tune description: <skill path>` (the skill exists but didn't trigger when it should have): hand to `create-skill` / `skill-creator` and run its description-optimization guidance.
- `new skill via create-skill: <kebab-name>`: hand creation to `create-skill` / `skill-creator`. Do not invent the shape ad hoc.

If your environment ships a SKILL.md validator (such as `skill-creator/scripts/quick_validate.py`), run it on every touched skill before declaring done.

## 6. Summarize for the user

Short list, no preamble:

- Edits applied: `<skill path>`. What changed, one line each.
- New skills created: `<skill path>`. One line each (rare).
- Backlog filed to the devex tracker: `<issue title>` (`<tags>`). One line each.
- Dropped: one line per rejected finding + reason from the synthesizer.
