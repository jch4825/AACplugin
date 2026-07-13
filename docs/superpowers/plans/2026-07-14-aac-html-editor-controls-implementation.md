# AAC HTML Editor Controls Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Complete the AAC Card Maker plugin and generate an offline standalone A4 HTML editor with global label font sizing and native pointer-based image positioning and proportional resizing.

**Architecture:** A deterministic PowerShell builder validates card JSON, embeds local images as data URLs, and injects only initial state into a fixed HTML template. The template uses CSS and browser-native JavaScript pointer events for editing, persistence, and printing; no external library, server, database, or additional AI call is involved.

**Tech Stack:** Codex plugin manifest and skill Markdown, PowerShell 5.1+, standalone HTML/CSS/JavaScript, plain PowerShell tests, Chrome/Edge browser.

## Global Constraints

- Use plugin name `aac-card-maker` and skill name `create-aac-cards`.
- Support `cards_per_page` values `1`, `2`, `4`, and `8`, defaulting to `4`.
- Generate a single offline HTML file with embedded images and no external JavaScript.
- Use one global `fontSize` setting and per-card `imageTransform: { scale, x, y }` state.
- Double-clicking an image selects it; dragging moves it; dragging a corner handle resizes it proportionally.
- Clip transformed images to their card image frame and hide all editing affordances during printing.
- Do not require Node.js, npm, Python, a web server, a database, a separate OpenAI API key, or a PDF library at runtime.
- Never overwrite an existing output HTML file.
- Preserve exact Korean labels in HTML and do not put label text into generated card artwork.

---

### Task 1: Complete the plugin workflow and metadata

**Files:**
- Modify: `plugins/aac-card-maker/.codex-plugin/plugin.json`
- Modify: `plugins/aac-card-maker/skills/create-aac-cards/SKILL.md`
- Modify: `plugins/aac-card-maker/skills/create-aac-cards/agents/openai.yaml`
- Create: `plugins/aac-card-maker/skills/create-aac-cards/references/profile-schema.md`
- Create: `plugins/aac-card-maker/skills/create-aac-cards/references/aac-image-guidance.md`
- Create: `plugins/aac-card-maker/skills/create-aac-cards/profiles/default.md`
- Create: `tests/skill-scenarios.md`

**Interfaces:**
- Consumes: natural-language AAC card requests and optional existing profile Markdown.
- Produces: card input JSON shaped as `{ title, profile_alias, cards_per_page, cards: [{ id, label, image_path }] }` and invokes `build-aac-html.ps1`.

- [ ] **Step 1: Record workflow acceptance scenarios**

Create scenarios asserting that the skill offers existing/new/default profiles, asks the six profile fields one at a time, accepts `모름`, clarifies only ambiguous card meanings, and falls back to one text-free image prompt per card when image generation is unavailable.

- [ ] **Step 2: Verify the current scaffold fails**

Run:

```powershell
rg -n "\[TODO|Structuring This Skill|Local developer" plugins/aac-card-maker
```

Expected: matches in `SKILL.md` or `plugin.json`.

- [ ] **Step 3: Implement the minimal complete workflow**

Set the manifest name/version/description and Korean interface copy; make `SKILL.md` load both references, select a profile before image work, prepare exact-label JSON, and run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File <plugin-root>/scripts/build-aac-html.ps1 -InputJson <cards.json> -OutputHtml <result.html>
```

Define profile keys exactly as `alias`, `visual_style`, `visual_complexity`, `concept_range`, `sensory_constraints`, and `card_size_constraints`. Require prompts to contain one meaning, a central subject, minimal background, consistent profile style, no text, and no watermark.

- [ ] **Step 4: Validate and commit**

Run the skill and plugin validators, confirm the `rg` command has no matches, then commit only Task 1 files as `feat: complete AAC card skill`.

---

### Task 2: Define the builder and editor contract with failing tests

**Files:**
- Create: `tests/fixtures/cards.json`
- Create: `tests/fixtures/card.svg`
- Create: `tests/build-aac-html.Tests.ps1`
- Create: `tests/run-tests.ps1`

**Interfaces:**
- Consumes: `build-aac-html.ps1 -InputJson <path> -OutputHtml <path>`.
- Produces: a UTF-8 standalone HTML file and nonzero exit status for invalid input, missing images, invalid layout, or an existing output.

- [ ] **Step 1: Create deterministic fixtures**

Use a text-free SVG and JSON containing label `물 마시기`, relative `image_path: "card.svg"`, and `cards_per_page: 4`.

- [ ] **Step 2: Write contract assertions**

Use plain helpers `Assert-True` and `Assert-Contains`. Assert the generated file contains `data:image/svg+xml;base64,`, the Korean label, `@page`, `A4 portrait`, `window.print()`, `saveHtml`, all four `data-layout` values, `fontSize`, `setFontSize`, `imageTransform`, `pointerdown`, `dblclick`, `resize-handle`, `replaceImage`, `cloneCard`, `deleteCard`, and `moveCard`. Add negative cases for a missing image and an existing output whose content must remain unchanged.

- [ ] **Step 3: Add the suite runner and verify RED**

`tests/run-tests.ps1` enumerates `*.Tests.ps1`, prints `PASS: <name>` or `FAIL: <name>`, and exits `1` when any test fails.

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/run-tests.ps1
```

Expected: FAIL because `plugins/aac-card-maker/scripts/build-aac-html.ps1` does not exist.

- [ ] **Step 4: Commit RED tests**

Commit Task 2 files as `test: define AAC HTML editor contract`.

---

### Task 3: Implement the deterministic builder and offline editor

**Files:**
- Create: `plugins/aac-card-maker/scripts/build-aac-html.ps1`
- Create: `plugins/aac-card-maker/assets/aac-editor-template.html`
- Modify: `tests/build-aac-html.Tests.ps1`

**Interfaces:**
- PowerShell: mandatory string parameters `InputJson` and `OutputHtml`.
- Browser state: `{ title, profile_alias, cards_per_page, fontSize, cards: [{ id, label, image_data, imageTransform: { scale, x, y } }] }`.
- Browser functions: `normalizeState`, `render`, `setLayout`, `setFontSize`, `replaceImage`, `updateLabel`, `addCard`, `cloneCard`, `deleteCard`, `moveCard`, `selectImage`, `startImageDrag`, `startImageResize`, `saveHtml`.

- [ ] **Step 1: Implement validation and image embedding**

Reject an existing output before writing. Resolve each image relative to the JSON directory, accept `.png`, `.jpg`, `.jpeg`, `.gif`, `.webp`, and `.svg`, convert bytes with `[Convert]::ToBase64String`, replace `image_path` with `image_data`, add missing transform defaults, serialize with `ConvertTo-Json -Depth 10 -Compress`, replace `__AAC_DATA__` exactly once, and write UTF-8 without BOM.

- [ ] **Step 2: Implement A4 layout and global font sizing**

Use `@page { size: A4 portrait; margin: 0; }`, `.page` dimensions of `210mm` by `297mm`, `10mm` padding, `5mm` grid gaps, and four layout selectors. Add one range input with numeric display. `setFontSize(value)` clamps to `12..72`, assigns `state.fontSize`, updates `--card-font-size`, and keeps the value unchanged when layout changes.

- [ ] **Step 3: Implement image selection and pointer transforms**

Render each image inside an `overflow: hidden` frame and apply `translate(x%, y%) scale(scale)`. Double-click calls `selectImage(cardId)`. Pointer-down on the image captures the pointer and records starting coordinates; pointer movement updates bounded X/Y values. Four corner handles use the larger normalized X/Y delta to update scale within `0.25..4` while preserving aspect ratio. Pointer-up and pointer-cancel release capture and clear drag state. Clicking blank space or pressing Escape clears selection.

- [ ] **Step 4: Implement card operations and persistence**

Replacing an image resets its transform to `{ scale: 1, x: 0, y: 0 }`; cloning deep-copies its transform; new cards receive defaults. `saveHtml()` clones the document, replaces the embedded serialized state assignment with current JSON, removes transient selected/dragging classes, creates a `text/html;charset=utf-8` Blob, downloads it, and revokes the object URL.

- [ ] **Step 5: Add print isolation and verify GREEN**

Under `@media print`, hide `.toolbar`, `.edit-only`, `.selection-outline`, `.resize-handle`, and captions; remove the red dashed page border. Run the full PowerShell suite and both plugin validators. Expected: all tests and validators pass.

- [ ] **Step 6: Commit implementation**

Commit Task 3 files as `feat: add editable printable AAC HTML`.

---

### Task 4: Add an example, documentation, and end-to-end verification

**Files:**
- Create: `plugins/aac-card-maker/examples/sample-cards.json`
- Create: `plugins/aac-card-maker/examples/images/drink-water.svg`
- Create: `plugins/aac-card-maker/examples/images/toilet.svg`
- Generate: `plugins/aac-card-maker/examples/sample-aac-cards.html`
- Create: `plugins/aac-card-maker/README.md`

**Interfaces:**
- Consumes: two local text-free SVG files and the production builder.
- Produces: a reusable offline sample demonstrating exact Korean labels and persistent editing.

- [ ] **Step 1: Add sample assets and generate through production code**

Use labels `물 마시기` and `화장실 가기`, `profile_alias: "sample-student"`, and `cards_per_page: 4`. Run the production builder and confirm two embedded SVG data URLs.

- [ ] **Step 2: Document installation, dependencies, and usage**

State that runtime requires Codex, PowerShell 5.1+, a modern Chrome/Edge browser, and local images; image generation and browser PDF saving are optional. Document non-overwrite behavior, offline editing, global font sizing, image double-click/drag/resize, HTML saving, and A4 printing.

- [ ] **Step 3: Browser-check the complete flow**

Verify 1-card and 2-card layouts keep user-selected font size; image double-click shows selection; body drag moves; corner drag resizes proportionally and clips; replacement resets transform; saved HTML restores font and transforms; print preview hides all editing controls. Recheck 4/8 layouts and card add/clone/delete/move.

- [ ] **Step 4: Run final automated verification**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/run-tests.ps1
python C:/Users/tg/.codex/skills/.system/skill-creator/scripts/quick_validate.py plugins/aac-card-maker/skills/create-aac-cards
python C:/Users/tg/.codex/skills/.system/plugin-creator/scripts/validate_plugin.py plugins/aac-card-maker
rg -n "\[TODO|TBD|Structuring This Skill|Local developer" plugins/aac-card-maker tests
git diff --check
```

Expected: tests and validators exit `0`, `rg` returns no matches, and `git diff --check` prints nothing.

- [ ] **Step 5: Commit and push**

Commit Task 4 files as `docs: add verified AAC card example`, then push the current branch to its configured remote without force.
