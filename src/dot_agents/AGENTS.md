
## Artifact Server

Publish every artifact you make for the person to read or try to the Artifact Server at https://artifacts.adampaterson.dev. That covers HTML mocks and prototypes, reports, diagrams, rendered docs and finished static sites. Use its `artifacts` MCP server. In Pi, call it through mcporter: `mcporter call artifacts.<tool>`.

- Pick the project whose name matches the repo or client (`project_list`). Use Default when none fits. Ask before creating a project.
- Publish real files from disk only: `artifact_create_upload`, PUT the bytes, then `artifact_commit_upload`. To update an artifact, publish a new version of it (`artifact_get` first, then pass `expectedCurrentVersionId`), not a new artifact.
- Tag each artifact with the repo name.
- Give the person `links.review` first. Never put bootstrap URLs or credentials in chat.
- In the Plannotator Inbox, attach the local file (`attachments`, or a `Prototype:` line for an option) so it shows in the message, and put the review link beside it.
