# Profile schema

Store one pseudonymous profile per Markdown file under `profiles/`. Use exactly these six YAML keys in this order:

```yaml
---
alias: sample-student
visual_style: 사실적이지만 단순한 삽화
visual_complexity: 핵심 대상 하나와 최소 배경
concept_range: 구체적인 사물과 행동
sensory_constraints: 고대비·번쩍임·복잡한 무늬 피하기
card_size_constraints: A4 한 페이지에 4장
---
```

Ask one field per message when creating a profile. `alias` must be a pseudonym safe for a filename. If the answer is `모름`, use the corresponding value above; for `alias`, use a new non-identifying alias such as `student-1` and confirm it is not already present.

Do not add real names, diagnoses, birth dates, school identifiers, contact details, or clinical records. Do not overwrite an existing profile without explicit approval.
