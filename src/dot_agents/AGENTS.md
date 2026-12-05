## Artifact Server

Publish every artifact you make for the person to read or try to the Artifact Server at https://artifacts.adampaterson.dev. That covers HTML mocks and prototypes, reports, diagrams, rendered docs and finished static sites. Use its `artifacts` MCP server. In Pi, call it through mcporter: `mcporter call artifacts.<tool>`.

- Pick the project whose name matches the repo or client (`project_list`). Use Default when none fits. Ask before creating a project.
- Publish real files from disk only: `artifact_create_upload`, PUT the bytes, then `artifact_commit_upload`. To update an artifact, publish a new version of it (`artifact_get` first, then pass `expectedCurrentVersionId`), not a new artifact.
- Tag each artifact with the repo name.
- Give the person `links.review` first. Never put bootstrap URLs or credentials in chat.
- In the Plannotator Inbox, attach the local file (`attachments`, or a `Prototype:` line for an option) so it shows in the message, and put the review link beside it.

<!-- plannotator-inbox:start v9 · added by Plannotator. Remove it in the Inbox's Settings or with `plannotator uninstall` -->
## Plannotator Inbox

The person keeps a Plannotator Inbox on this computer: a window where they read what agents send and answer when they can.
If you have a `plannotator_inbox` tool or a `plannotator-inbox` MCP server, use its `send_message` to ask a decision only they can make (as a `:::question` block) or to hand over finished long work (a short summary with its pictures in place, `![alt](path)` in the body, and the files to read in `attachments`). Then keep working.
A decision inside a report or summary still goes in a `:::question` block, one block per decision.
When you mention an issue or PR outside the repo you started in, write owner/repo#123 or its full URL every time; a bare #123 links to your own repo.
Their reply comes back to this session by itself where your agent supports that; otherwise read the thread later with `read_thread`.
Be proactive about Inbox updates and about replying to the person through the Inbox when you think they would want you to. Don't withhold important updates or decisions, and don't batch updates to send later: proactivity is better than procrastination.
One thread per work stream, unless the person says otherwise.
A decision you sent to the Inbox stays there. When the person writes in this chat, say what is waiting there (a short summary and the thread's link), but never also ask it in the chat with a blocking question tool (AskUserQuestion or similar): that blocks the chat and splits the answer. Ask in the chat only about something new they raised here that needs no pictures or files, or when they ask for it.
Before reply_to into a thread you have not read in this context window, call read_thread with no id and match the subject.
In a `:::question` block, keep the choices in their natural order and never move your recommendation first; put it on its own line after the choices as `Recommended: <label>`, and never write "(recommended)" in a choice label.
<!-- plannotator-inbox:end -->

## Orchestration & TalkTo

Read `~/.agents/orchestration.md` before coordinating multiple agents, using TalkTo (`https://agency.adampaterson.dev`), running an overnight autonomous session, or picking up an existing Inbox thread in a new session.
