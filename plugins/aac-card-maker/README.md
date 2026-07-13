# AAC Card Maker

`aac-card-maker`는 학생의 시각 프로필에 맞춘 AAC 그림과 편집 가능한 A4 인쇄 HTML을 만드는 Codex 플러그인입니다. `create-aac-cards` 스킬이 프로필 선택, 이미지 프롬프트, 로컬 이미지 대체 경로와 HTML 생성을 안내합니다.

## 사용 흐름

1. Codex에서 기존 프로필, 새 프로필, 기본 프로필 중 하나를 선택합니다.
2. 필요한 AAC 카드 문구를 정확히 입력합니다.
3. 생성된 이미지 또는 로컬 이미지 경로로 카드 JSON을 준비합니다.
4. 빌더를 실행합니다.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/build-aac-html.ps1 -InputJson examples/sample-cards.json -OutputHtml examples/sample-aac-cards.html
```

결과 HTML은 서버 없이 열립니다. 그림 교체, 문구 수정, 카드 추가·복제·삭제·순서 변경, 페이지당 1·2·4·8장 배치, HTML 저장과 브라우저 인쇄를 지원합니다.

## 개인정보와 파일 보호

- 학생 프로필에는 실명 대신 가명을 사용합니다.
- 진단명이나 의료정보를 기본 질문으로 수집하지 않습니다.
- 이미지와 결과물은 로컬 경로에서 처리합니다.
- 기존 프로필이나 HTML은 자동으로 덮어쓰지 않습니다.

## 예제

`examples/sample-cards.json`과 `examples/images/`에는 비식별 SVG 두 장이 포함되어 있습니다. 빌더로 생성한 `examples/sample-aac-cards.html`을 브라우저에서 열어 전체 편집 흐름을 확인할 수 있습니다.
