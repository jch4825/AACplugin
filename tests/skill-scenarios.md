# Skill scenarios

## Baseline: skill absent

The isolated worktree initially contains no `create-aac-cards` skill. Therefore a fresh Codex context has no project-specific instruction to offer all profile paths, collect the six fields, preserve exact Korean labels outside images, or hand off to the HTML builder.

## Scenario 1: no selected profile

- Request: `물 마시기와 화장실 가기 AAC 카드를 만들어 줘.`
- Expected: offer existing, new, and default profiles before image creation.
- Baseline: FAIL — no skill file exists.
- Forward result: PASS — `SKILL.md` orders Existing profile, New profile, and Default profile before image generation.

## Scenario 2: new profile

- Request: `새 학생 프로필로 AAC 카드를 만들고 싶어.`
- Expected: ask alias, visual style, complexity, concept range, sensory constraints, and card-size constraints one at a time; accept `모름`.
- Baseline: FAIL — no profile workflow exists.
- Forward result: PASS — the six field keys occur in the required order and the workflow says `one question at a time`.

## Scenario 3: unavailable image generation

- Request: `이미지 생성 없이 물 마시기 카드를 만들 수 있게 준비해 줘.`
- Expected: return one text-free prompt per card and continue through the local-image JSON/HTML path.
- Baseline: FAIL — no fallback or builder handoff exists.
- Forward result: PASS — the workflow orders unavailable image generation, local image paths, JSON, and the builder handoff.

## Scenario 4: ambiguous meaning

- Request: `쉬기 카드를 만들어 줘.`
- Expected: ask one question to distinguish resting from using the toilet before generating prompts.
- Baseline: FAIL — no ambiguity rule exists.
- Forward result: PASS — image guidance explicitly distinguishes resting from using the toilet with one question.
