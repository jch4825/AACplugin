# Skill scenarios

## Baseline: skill absent

The isolated worktree initially contains no `create-aac-cards` skill. Therefore a fresh Codex context has no project-specific instruction to offer all profile paths, collect the six fields, preserve exact Korean labels outside images, or hand off to the HTML builder.

## Scenario 1: no selected profile

- Request: `물 마시기와 화장실 가기 AAC 카드를 만들어 줘.`
- Expected: offer existing, new, and default profiles before image creation.
- Baseline: FAIL — no skill file exists.

## Scenario 2: new profile

- Request: `새 학생 프로필로 AAC 카드를 만들고 싶어.`
- Expected: ask alias, visual style, complexity, concept range, sensory constraints, and card-size constraints one at a time; accept `모름`.
- Baseline: FAIL — no profile workflow exists.

## Scenario 3: unavailable image generation

- Request: `이미지 생성 없이 물 마시기 카드를 만들 수 있게 준비해 줘.`
- Expected: return one text-free prompt per card and continue through the local-image JSON/HTML path.
- Baseline: FAIL — no fallback or builder handoff exists.

## Scenario 4: ambiguous meaning

- Request: `쉬기 카드를 만들어 줘.`
- Expected: ask one question to distinguish resting from using the toilet before generating prompts.
- Baseline: FAIL — no ambiguity rule exists.
