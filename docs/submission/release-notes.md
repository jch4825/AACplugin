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

## AAC Card Maker 0.3.0

This update adds lightweight typography controls to the standalone A4 editor.

- Change the default font family and label size for the whole card set while edit mode is enabled.
- Override font family or size on an individual card when a longer label needs different treatment.
- Reset a card to the global defaults or clear all card-level overrides with one action.
- Preserve the existing image replacement, image positioning, layout, save, and print behavior.
