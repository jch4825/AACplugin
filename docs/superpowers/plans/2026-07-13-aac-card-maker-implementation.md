# AAC Card Maker Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build an installable Codex plugin that creates profile-adapted AAC images and editable, printable standalone A4 HTML files.

**Architecture:** The `create-aac-cards` skill owns profile selection and image-generation guidance. A deterministic PowerShell builder validates JSON, embeds local images, and injects state into a standalone HTML editor; plain PowerShell tests verify the builder and browser-facing contracts without external dependencies.

**Tech Stack:** Codex plugin manifest, Markdown skill, YAML agent metadata, PowerShell 5.1+, standalone HTML/CSS/JavaScript, Git.

## Global Constraints

- Use plugin name `aac-card-maker` and skill name `create-aac-cards`.
- Store profiles as one Markdown file per pseudonym; never request real names or diagnoses by default.
- Ask the six profile questions one at a time and accept `모름`.
- Put no label text in generated images; render exact Korean labels in HTML.
- Produce one offline standalone HTML file with embedded images and no server dependency.
- Support 1, 2, 4, and 8 cards per portrait A4 page, defaulting to 4.
- Use 10mm page margins, 5mm gaps, 4:5 cards, and `object-fit: contain`.
- Show red dashed A4 boundaries only on screen and hide editor controls in print.
- Use the browser print dialog; do not add a PDF generator.
- Do not overwrite profiles or output HTML automatically.

---

### Task 1: Complete and validate the plugin skill

**Files:**
- Modify: `plugins/aac-card-maker/.codex-plugin/plugin.json`
- Modify: `plugins/aac-card-maker/skills/create-aac-cards/SKILL.md`
- Modify: `plugins/aac-card-maker/skills/create-aac-cards/agents/openai.yaml`
- Create: `plugins/aac-card-maker/skills/create-aac-cards/references/profile-schema.md`
- Create: `plugins/aac-card-maker/skills/create-aac-cards/references/aac-image-guidance.md`
- Create: `plugins/aac-card-maker/skills/create-aac-cards/profiles/default.md`
- Create: `tests/skill-scenarios.md`

**Interfaces:**
- Consumes: natural-language requests for one or more AAC cards.
- Produces: profile Markdown fields `alias`, `visual_style`, `visual_complexity`, `concept_range`, `sensory_constraints`, `card_size_constraints`; image files or prompts; builder input JSON.

- [ ] **Step 1: Replace the plugin manifest defaults**

Use this validated manifest shape:

```json
{
  "name": "aac-card-maker",
  "version": "0.1.0",
  "description": "Create profile-adapted AAC cards and editable A4 print layouts.",
  "author": { "name": "jch4825" },
  "skills": "./skills/",
  "interface": {
    "displayName": "AAC Card Maker",
    "shortDescription": "학생 맞춤 AAC 카드와 A4 인쇄물을 만듭니다.",
    "longDescription": "학생의 시각 특성에 맞는 AAC 이미지를 만들고 편집 가능한 단일 A4 HTML로 구성합니다.",
    "developerName": "jch4825",
    "category": "Productivity",
    "capabilities": [],
    "defaultPrompt": "학생 프로필을 선택하고 AAC 카드와 편집 가능한 A4 HTML을 만들어 주세요."
  }
}
```

- [ ] **Step 2: Record acceptance scenarios and prove the current skill fails**

Create `tests/skill-scenarios.md` with these exact cases:

```markdown
# Skill scenarios

## Scenario 1: no selected profile
Request: `물 마시기와 화장실 가기 AAC 카드를 만들어 줘.`
Expected: offer existing, new, and default profiles before image creation.

## Scenario 2: new profile
Expected: ask alias, visual style, complexity, concept range, sensory constraints, and card-size constraints one at a time; accept `모름`.

## Scenario 3: unavailable image generation
Expected: return one prompt per card and continue through the local-image JSON/HTML path.
```

Run `rg -n "\[TODO|Structuring This Skill" plugins/aac-card-maker/skills/create-aac-cards/SKILL.md`.
Expected: matches proving the skill is incomplete.

- [ ] **Step 3: Replace the TODO skill with the workflow**

Use this frontmatter:

```yaml
---
name: create-aac-cards
description: Create student-adapted AAC card images and editable printable A4 HTML. Use for AAC communication cards, visual schedules, choice boards, or Korean-labeled communication pictures.
---
```

The body must direct Codex to load both references; offer existing/new/default profiles; ask only the six fields one at a time; clarify only ambiguous card meanings; generate text-free images when available; otherwise return one prompt per card; create the documented JSON; invoke the builder; and report paths without overwriting files.

- [ ] **Step 4: Add profile and image references**

Define the record shape in `references/profile-schema.md`:

```markdown
---
alias: sample-student
visual_style: 사실적이지만 단순한 삽화
visual_complexity: 핵심 대상 하나와 최소 배경
concept_range: 구체적인 사물과 행동
sensory_constraints: 고대비·번쩍임·복잡한 무늬 피하기
card_size_constraints: A4 페이지당 4장
---
```

Document in `references/aac-image-guidance.md` that every prompt names one meaning, a central subject, a minimal background, a consistent style, no text, no watermark, and all profile constraints. Put the same six fields and default values in `profiles/default.md` with `alias: default`.

- [ ] **Step 5: Validate and commit**

Run:

```powershell
python C:/Users/tg/.codex/skills/.system/skill-creator/scripts/quick_validate.py plugins/aac-card-maker/skills/create-aac-cards
python C:/Users/tg/.codex/skills/.system/plugin-creator/scripts/validate_plugin.py plugins/aac-card-maker
rg -n "\[TODO|TBD|Structuring This Skill" plugins/aac-card-maker
```

Expected: validators exit 0 and `rg` has no matches. Then run:

```powershell
git add plugins/aac-card-maker tests/skill-scenarios.md .agents/plugins/marketplace.json
git commit -m "feat: complete AAC card skill"
```

---

### Task 2: Define the standalone HTML builder contract with failing tests

**Files:**
- Create: `tests/fixtures/cards.json`
- Create: `tests/fixtures/card.svg`
- Create: `tests/build-aac-html.Tests.ps1`
- Create: `tests/run-tests.ps1`

**Interfaces:**
- Consumes: `{ title, profile_alias, cards_per_page, cards: [{ id, label, image_path }] }`.
- Produces: expected command `scripts/build-aac-html.ps1 -InputJson <path> -OutputHtml <path>` and assertions for its HTML contract.

- [ ] **Step 1: Add deterministic fixtures**

Use an SVG with a blue circle and no embedded words. Set `cards.json` to one card with label `물 마시기`, `cards_per_page: 4`, and `image_path: "card.svg"`.

- [ ] **Step 2: Write the failing builder test**

Create these helpers at the top of `tests/build-aac-html.Tests.ps1`:

```powershell
$ErrorActionPreference = 'Stop'
function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw "ASSERTION FAILED: $Message" }
}
function Assert-Contains([string]$Text, [string]$Needle) {
    Assert-True ($Text.Contains($Needle)) "Missing: $Needle"
}
```

Copy the JSON and SVG into a temporary directory, invoke the absent builder, and assert these output literals after it exists: `data:image/svg+xml;base64,`, `물 마시기`, `@page`, `A4 portrait`, `window.print()`, `object-fit: contain`, `data-layout="1"`, `data-layout="2"`, `data-layout="4"`, `data-layout="8"`, `saveHtml`, `replaceImage`, `cloneCard`, `deleteCard`, and `moveCard`.

Add two negative cases: a missing image must return nonzero; an existing output must return nonzero and preserve its original content.

- [ ] **Step 3: Add the suite entry point and confirm RED**

`tests/run-tests.ps1` must enumerate `*.Tests.ps1`, invoke each file, print `PASS: <file>` for success, count failures, and exit 1 if any fail.

Run `powershell -NoProfile -ExecutionPolicy Bypass -File tests/run-tests.ps1`.
Expected: FAIL because the builder does not exist.

- [ ] **Step 4: Commit the red tests**

```powershell
git add tests
git commit -m "test: define standalone AAC HTML contract"
```

---

### Task 3: Implement the builder and offline editor

**Files:**
- Create: `plugins/aac-card-maker/scripts/build-aac-html.ps1`
- Create: `plugins/aac-card-maker/assets/aac-editor-template.html`
- Modify: `plugins/aac-card-maker/skills/create-aac-cards/SKILL.md`
- Modify: `tests/build-aac-html.Tests.ps1`

**Interfaces:**
- Consumes: mandatory `-InputJson` and `-OutputHtml` paths.
- Produces: a UTF-8 standalone HTML and browser functions `render`, `setLayout`, `replaceImage`, `updateLabel`, `addCard`, `cloneCard`, `deleteCard`, `moveCard`, `saveHtml`.

- [ ] **Step 1: Implement validation and image embedding**

The PowerShell script must reject an existing output, resolve image paths relative to the JSON file, validate `cards_per_page -in 1,2,4,8`, and map `.png`, `.jpg`, `.jpeg`, `.gif`, `.webp`, `.svg` to MIME types. Convert bytes with `[Convert]::ToBase64String`, replace `image_path` with `image_data`, serialize with `ConvertTo-Json -Depth 8 -Compress`, replace `__AAC_DATA__`, and write UTF-8 without BOM.

- [ ] **Step 2: Add the A4 HTML/CSS shell**

Include these browser contracts:

```css
@page { size: A4 portrait; margin: 0; }
.page { width: 210mm; height: 297mm; padding: 10mm; border: 2px dashed #d22; }
.cards { display: grid; gap: 5mm; }
.card { aspect-ratio: 4 / 5; overflow: hidden; }
.card-image { height: 80%; display: grid; place-items: center; }
.card-image img { width: 100%; height: 100%; object-fit: contain; }
.card-label { height: 20%; display: grid; place-items: center; }
@media print {
  .toolbar, .edit-only, .page-caption { display: none !important; }
  .page { border: 0; break-after: page; }
}
```

Add layout buttons with `data-layout="1"`, `2`, `4`, `8`, plus card-add, HTML-save, and `window.print()` buttons.

- [ ] **Step 3: Implement all state operations**

Initialize `const state = __AAC_DATA__;`. `render()` splits cards into page-sized slices and constructs `<img>`, editable label, file input, clone/delete/up/down controls. `replaceImage` uses `FileReader.readAsDataURL`; `updateLabel` changes a matching label; `addCard` and `cloneCard` create unique IDs; `deleteCard` removes one; `moveCard` swaps within bounds; `setLayout` accepts only `[1,2,4,8]` and rerenders.

`saveHtml()` clones `document.documentElement`, replaces the serialized `const state = ...;` assignment with current JSON, prepends `<!doctype html>`, creates a `text/html;charset=utf-8` Blob, triggers a temporary download link, and revokes its object URL.

- [ ] **Step 4: Document the invocation and run GREEN verification**

Add this command to `SKILL.md`:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File <plugin-root>/scripts/build-aac-html.ps1 -InputJson <cards.json> -OutputHtml <result.html>
```

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/run-tests.ps1
python C:/Users/tg/.codex/skills/.system/skill-creator/scripts/quick_validate.py plugins/aac-card-maker/skills/create-aac-cards
python C:/Users/tg/.codex/skills/.system/plugin-creator/scripts/validate_plugin.py plugins/aac-card-maker
```

Expected: only PASS lines and validator exit code 0.

- [ ] **Step 5: Commit**

```powershell
git add plugins/aac-card-maker tests/build-aac-html.Tests.ps1
git commit -m "feat: generate editable printable AAC HTML"
```

---

### Task 4: Forward-test and tighten the skill workflow

**Files:**
- Modify: `tests/skill-scenarios.md`
- Modify: `plugins/aac-card-maker/skills/create-aac-cards/SKILL.md`
- Modify: `plugins/aac-card-maker/skills/create-aac-cards/references/aac-image-guidance.md`

**Interfaces:**
- Consumes: natural-language AAC requests in fresh contexts.
- Produces: recorded evidence for profile selection, ambiguity handling, fallback prompts, and HTML handoff.

- [ ] **Step 1: Run the no-profile scenario**

Use `물 마시기와 화장실 가기 AAC 카드를 만들어 줘.` and record that all three profile paths appear before card generation.

- [ ] **Step 2: Run the ambiguous-word scenario**

Use a default-profile request containing `쉬기` and record that exactly one meaning question distinguishes resting from using the toilet before prompt generation.

- [ ] **Step 3: Run the image fallback scenario**

Treat image generation as unavailable. Record that the result contains one text-free prompt per card, required JSON fields, and the builder command.

- [ ] **Step 4: Fix only observed gaps, revalidate, and commit**

For each failed assertion, add one imperative sentence to the relevant workflow or image reference, rerun the case, and record `PASS`. Then run:

```powershell
python C:/Users/tg/.codex/skills/.system/skill-creator/scripts/quick_validate.py plugins/aac-card-maker/skills/create-aac-cards
python C:/Users/tg/.codex/skills/.system/plugin-creator/scripts/validate_plugin.py plugins/aac-card-maker
git add plugins/aac-card-maker/skills tests/skill-scenarios.md
git commit -m "test: verify AAC skill workflow"
```

Expected: validators exit 0 and every scenario is recorded as PASS.

---

### Task 5: Add a representative example and run final verification

**Files:**
- Create: `plugins/aac-card-maker/examples/sample-cards.json`
- Create: `plugins/aac-card-maker/examples/images/drink-water.svg`
- Create: `plugins/aac-card-maker/examples/images/toilet.svg`
- Generate: `plugins/aac-card-maker/examples/sample-aac-cards.html`
- Create: `plugins/aac-card-maker/README.md`

**Interfaces:**
- Consumes: two non-identifying SVG illustrations and Korean labels.
- Produces: a reusable offline sample and installation/usage instructions.

- [ ] **Step 1: Add sample input and images**

Use labels `물 마시기` and `화장실 가기`, `profile_alias: "sample-student"`, `cards_per_page: 4`, and relative SVG paths. SVGs contain no person names or embedded label text.

- [ ] **Step 2: Generate the sample through production code**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File plugins/aac-card-maker/scripts/build-aac-html.ps1 -InputJson plugins/aac-card-maker/examples/sample-cards.json -OutputHtml plugins/aac-card-maker/examples/sample-aac-cards.html
```

Expected: one HTML containing two `data:image/svg+xml;base64,` URLs.

- [ ] **Step 3: Browser-check the complete flow**

Open the sample and verify: four-card layout on load; exact labels; uncropped replacement images; add/clone/delete/up/down; all four layouts; saved HTML reopening with edits; print preview hiding toolbar, controls, captions, and red borders while retaining A4 pages.

- [ ] **Step 4: Add usage documentation**

`README.md` names the plugin and skill, shows the Task 3 builder command, explains profile privacy and non-overwrite behavior, and links the sample HTML.

- [ ] **Step 5: Run final verification and commit**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/run-tests.ps1
python C:/Users/tg/.codex/skills/.system/skill-creator/scripts/quick_validate.py plugins/aac-card-maker/skills/create-aac-cards
python C:/Users/tg/.codex/skills/.system/plugin-creator/scripts/validate_plugin.py plugins/aac-card-maker
rg -n "\[TODO|TBD|Structuring This Skill" plugins/aac-card-maker tests
git diff --check
```

Expected: tests and validators exit 0, `rg` has no matches, and `git diff --check` emits nothing. Then run:

```powershell
git add plugins/aac-card-maker
git commit -m "docs: add verified AAC card example"
```
