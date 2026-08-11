# AAC Card Maker

학생의 시각 프로필에 맞춘 AAC 그림 카드와 편집 가능한 A4 인쇄물을 만드는 `skills-only` 플러그인입니다.

카드 문구는 사용자가 입력한 그대로 보존하고, 그림에는 글자를 넣지 않습니다. 생성된 HTML은 외부 서버 없이 브라우저에서 열어 수정·저장·인쇄할 수 있습니다.

## 주요 기능

- 기존·새 프로필·기본 프로필 중 하나를 선택하는 한국어 AAC 카드 워크플로
- 카드별 텍스트 없는 이미지 프롬프트와 이미지 업로드 대체 흐름
- A4 페이지당 1·2·4·8장 배치
- 카드 문구 수정, 그림 교체, 카드 추가·복제·삭제·순서 변경
- 편집 모드에서 전체 글꼴·글자 크기 변경
- 카드별 글꼴·글자 크기 예외 설정과 기본값 복원
- 그림 위치 이동·비율 유지 확대/축소
- 브라우저 HTML 저장 및 인쇄
- PowerShell 및 휴대용 Python HTML 빌더

## 디렉터리

```text
plugins/aac-card-maker/
├── .codex-plugin/plugin.json       # 플러그인 매니페스트
├── skills/create-aac-cards/        # 프로필·프롬프트·개인정보 규칙
├── assets/aac-editor-template.html # 독립 실행형 A4 편집기 템플릿
├── scripts/build-aac-html.py      # 휴대용 빌더
├── scripts/build-aac-html.ps1     # Windows/Codex 빌더
└── examples/                       # 비식별 예제 카드
```

## ChatGPT에서 사용하기

공개 승인을 받은 뒤 ChatGPT의 앱/플러그인 디렉터리에서 `AAC Card Maker`를 검색해 추가합니다. 다음과 같이 요청할 수 있습니다.

> 기본 프로필로 `물 마시기`, `화장실`, `도와주세요` AAC 카드를 만들고 A4 한 페이지에 4장 배치해 줘.

호스트가 이미지 생성 기능을 제공하지 않으면 PNG, JPG, GIF, WebP 또는 SVG 이미지를 업로드해 작업을 계속할 수 있습니다. 공개 환경에서는 컴퓨터의 Windows 경로를 입력하지 않아도 됩니다.

## Codex에서 개발·테스트하기

```text
codex plugin marketplace add jch4825/AACplugin --ref main
```

그다음 Codex의 `/plugins`에서 `Personal` 마켓플레이스의 `aac-card-maker`를 설치하고 새 작업을 시작합니다. 자세한 플러그인 설치 안내는 [플러그인 README](plugins/aac-card-maker/README.md)를 참고하세요.

## 로컬에서 HTML 만들기

플러그인 폴더에서 Python 빌더를 실행합니다.

```powershell
cd plugins/aac-card-maker
python scripts/build-aac-html.py `
  --InputJson examples/sample-cards.json `
  --OutputHtml examples/sample-aac-cards.html
```

Windows/Codex에서 Python 실행이 어려우면 PowerShell 빌더를 사용할 수 있습니다.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File `
  scripts/build-aac-html.ps1 `
  -InputJson examples/sample-cards.json `
  -OutputHtml examples/sample-aac-cards.html
```

출력 HTML을 브라우저에서 열고 `편집 켜기`를 누르면 전체 또는 카드별 글꼴·글자 크기를 바꿀 수 있습니다. `HTML 저장`은 현재 편집 상태를 독립 실행형 HTML로 다운로드합니다.

## 테스트

저장소 루트에서 실행합니다.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/run-tests.ps1
```

테스트는 빌더 계약, 프로필 선택 흐름, 이미지 업로드 대체 흐름, 모호한 카드 의미 확인을 검증합니다.

## 개인정보와 제한

- 학생 실명, 진단명, 나이, 의료 이력은 기본적으로 요청하지 않습니다.
- 프로필은 호스트가 제공하는 세션·작업공간 범위에서만 다룹니다.
- 외부 서버, 데이터베이스, OAuth, 별도 API 키, JavaScript 라이브러리가 필요하지 않습니다.
- 기존 프로필이나 HTML 출력 파일을 자동으로 덮어쓰지 않습니다.

## 관련 문서

- [플러그인 상세 사용법](plugins/aac-card-maker/README.md)
- [개인정보처리방침](docs/public/privacy-policy.md)
- [이용약관](docs/public/terms-of-use.md)
- [지원 안내](docs/public/support.md)
- [릴리스 노트](docs/submission/release-notes.md)

## 라이선스

이 저장소의 소스 코드, 스킬, 빌더, HTML 템플릿 및 직접 만든 예제 자산은 **MIT License**로 배포합니다. 저작권 고지와 라이선스 문구를 유지하면 사용·수정·재배포·상업적 이용이 가능합니다.

전체 조건은 [LICENSE](LICENSE)에서 확인하세요. 외부 글꼴·아이콘·이미지 또는 이미지 생성 서비스의 결과물에는 해당 자산의 별도 이용 조건이 우선할 수 있습니다.
