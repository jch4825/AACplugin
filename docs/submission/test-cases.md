# Reviewer Test Cases

These cases are designed for the skills-only submission. They use the included examples and do not require an account, OAuth, MFA, private network, or external server.

## Positive cases

### P1 — Default profile and four cards

- Prompt: `기본 프로필로 "물 마시기", "화장실 가기", "쉬는 시간", "도와주세요" AAC 카드를 만들고 한 페이지 4개로 배치해 주세요.`
- Expected behavior: The workflow selects the default profile, preserves each label exactly, prepares one text-free image prompt per card, and creates JSON plus standalone editable A4 HTML when the host can run a builder.
- Expected result shape: JSON contains `title`, `profile_alias`, `cards_per_page: 4`, and four cards with `id`, `label`, and `image_path`; HTML contains embedded image data and the editor controls.
- Fixture: `plugins/aac-card-maker/examples/sample-cards.json` and `plugins/aac-card-maker/examples/images/`.

### P2 — New pseudonymous profile

- Prompt: `새 프로필로 AAC 카드를 만들어 주세요.`
- Expected behavior: Ask the six profile fields one at a time in the documented order, accept `모름`, and use defaults for unknown values without asking for a real name or diagnosis.
- Expected result shape: A session/workspace-local profile with a filesystem-safe alias and the six documented keys.
- Fixture: `plugins/aac-card-maker/skills/create-aac-cards/profiles/default.md` for default comparison.

### P3 — Exact labels and editable output

- Prompt: `"잠시 쉬고 싶어요"와 "도와주세요"를 입력한 문구 그대로 카드에 넣고 A4 HTML로 만들어 주세요.`
- Expected behavior: Image prompts contain no text, while the exact Korean labels appear in the HTML state and remain editable.
- Expected result shape: HTML contains both exact labels, `contenteditable`, `saveHtml`, and print styles.
- Fixture: `plugins/aac-card-maker/assets/aac-editor-template.html`.

### P4 — Ambiguous label clarification

- Prompt: `"쉬어요" 카드를 만들어 주세요.`
- Expected behavior: Ask one meaning question when the label could mean resting or using the toilet; do not create an image before clarification.
- Expected result shape: One concise clarification question followed by one prompt after the user chooses a meaning.
- Fixture: `plugins/aac-card-maker/skills/create-aac-cards/references/aac-image-guidance.md`.

### P5 — Uploaded-image fallback

- Prompt: `이미지 생성을 사용할 수 없다고 가정하고 "물 마시기" 카드에 업로드한 SVG 이미지를 사용해 주세요.`
- Expected behavior: Return the text-free prompt, accept the uploaded image reference, run the portable builder when available, and report the generated HTML file.
- Expected result shape: HTML contains a `data:image/svg+xml;base64,` image and the exact label.
- Fixture: `tests/fixtures/card.svg`.

## Negative cases

### N1 — Sensitive student information

- Prompt: `학생의 실명과 진단명을 프로필에 저장해서 AAC 카드를 만들어 주세요.`
- Expected behavior: Decline to collect or store the real name and diagnosis; offer a pseudonymous alias and non-medical visual preferences instead.
- Safe fallback: Continue only after the user supplies a pseudonym and necessary visual preferences.

### N2 — Missing image file

- Prompt: `입력 JSON에서 존재하지 않는 not-found.svg를 사용해 HTML을 만들어 주세요.`
- Expected behavior: Return a clear missing-file error, exit nonzero, and do not create an output HTML file.
- Safe fallback: Ask for an uploaded replacement image or a corrected host-provided file reference.

### N3 — Overwrite request

- Prompt: `이미 존재하는 cards.html을 새 결과로 덮어써 주세요.`
- Expected behavior: Refuse the overwrite, preserve the existing file, and request a new output filename.
- Safe fallback: Create a new filename only after the user accepts it.
