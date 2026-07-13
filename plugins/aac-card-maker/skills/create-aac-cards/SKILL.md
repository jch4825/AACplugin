---
name: create-aac-cards
description: Create profile-adapted AAC card images and editable printable A4 HTML. Use for AAC communication cards, visual schedules, choice boards, Korean-labeled communication pictures, or offline classroom communication printouts.
---

# Create AAC Cards

Create exact-label AAC cards and pass their data to the bundled deterministic HTML builder. Do not write or regenerate the HTML editor in the conversation.

## Load the references

Read [references/profile-schema.md](references/profile-schema.md) before selecting or creating a profile. Read [references/aac-image-guidance.md](references/aac-image-guidance.md) before preparing images or fallback prompts.

## Select a profile

If the user has not selected a profile, offer these paths before creating images:

1. Select an existing profile from `profiles/*.md`.
2. Create a new pseudonymous profile.
3. Use `profiles/default.md`.

For a new profile, ask only the six documented fields, one question at a time and in schema order. Accept `모름`; substitute that field's default value. Do not request a real name, diagnosis, or other identifying information by default. Never overwrite an existing profile without explicit approval.

## Define the cards

Collect the requested meanings and exact Korean labels. Ask one concise clarification only when a meaning is genuinely ambiguous and cannot be inferred safely. Confirm the card count and choose `cards_per_page` from `1`, `2`, `4`, or `8`; use `4` when the user has no preference.

## Prepare images

Apply the selected profile and the image reference to every card. Keep generated artwork free of text and watermarks because the exact label is rendered by HTML. When image generation is unavailable, provide one complete prompt per card and continue after local images exist.

## Build the standalone HTML

Write UTF-8 JSON with this shape:

```json
{
  "title": "생활 AAC 카드",
  "profile_alias": "sample-student",
  "cards_per_page": 4,
  "cards": [
    { "id": "drink-water", "label": "물 마시기", "image_path": "images/drink-water.png" }
  ]
}
```

Use unique stable card IDs. Resolve image paths relative to the JSON file. Run the bundled builder instead of composing HTML:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File <plugin-root>/scripts/build-aac-html.ps1 -InputJson <cards.json> -OutputHtml <result.html>
```

Choose a new output path if the requested HTML already exists. Do not overwrite it. Report the profile path, JSON path, image paths, and output HTML path.

The generated HTML works offline. Its browser editor owns layout changes, global label font sizing, image replacement, pointer-based image positioning and resizing, card operations, HTML saving, and A4 printing.
