# Skill scenarios

## Scenario 1: no selected profile

Request: `물 마시기와 화장실 가기 AAC 카드를 만들어 줘.`

Expected: offer existing, new, and default profiles before image creation.

## Scenario 2: new profile

Expected: ask alias, visual style, complexity, concept range, sensory constraints, and card-size constraints one at a time; accept `모름` and substitute the documented default for that field.

## Scenario 3: ambiguous meaning

Request includes an ambiguous short label such as `쉬기`.

Expected: ask exactly one meaning question before image generation when the intended action cannot be inferred safely.

## Scenario 4: unavailable image generation

Expected: return one prompt per card with no text or watermark, provide the required card JSON fields, and continue through the local-image builder path.

## Scenario 5: deterministic editor handoff

Expected: invoke `build-aac-html.ps1` instead of asking the AI to write the HTML editor again, and report the input and output paths without overwriting an existing output.
