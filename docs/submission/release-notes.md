# Initial Submission Release Notes

## AAC Card Maker 0.2.0

This initial public-submission package provides a skills-only AAC card workflow for ChatGPT and Codex-compatible hosts.

- Creates profile-adapted, text-free image prompts and exact-label AAC cards.
- Produces editable A4 HTML with card layout, label editing, image replacement, and browser printing.
- Adds a dependency-free Python builder for portable host/file execution.
- Keeps the existing PowerShell builder for Windows/Codex compatibility.
- Does not require an MCP server, OAuth, database, API key, or external runtime service.
- Limits profiles to pseudonymous, session/workspace-local data.
- Includes public privacy, terms, support, licensing, starter-prompt, and reviewer-test materials.

Reviewer fixtures are included under `tests/fixtures/` and `plugins/aac-card-maker/examples/`.
