# UI/UX Designer Agent for Kiro

Kiro CLI의 핵심 기능(**Custom Agent, Steering, Skills, Hooks, MCP, Specs**)을 **UI/UX 개선 업무**에 맞춰 사전 구성한 교보재입니다. 실제 업무를 수행하면서 자연스럽게 Kiro를 경험·내재화할 수 있도록 설계되었습니다.

---

## 1. 이 에이전트가 하는 일

웹 프론트엔드의 UI/UX 개선 작업을 end-to-end로 지원합니다.

- 기존 화면·코드 분석 (리버스엔지니어링)
- 개선안 Spec 작성 (요구사항·설계·태스크)
- variant 프로토타입 병렬 생성 (A/B/C)
- 접근성 감사 (WCAG 2.1 AA)
- A/B 실험 래핑 (피처 플래그·이벤트 트래킹)

도메인은 무관합니다. CRM, 어드민 툴, 고객 포털, 대시보드, 커머스 등 프론트엔드 UI를 가진 어떤 제품에도 적용 가능합니다.

## 2. 이 에이전트가 하지 않는 일

위 범위에 해당하지 않는 작업(예: 백엔드 API, 인프라 프로비저닝, DB 스키마, 보안 감사 등)은 수행하지 않습니다. 요청 시 에이전트가 범위 밖임을 안내하고 [다른 업무로 확장하기](#7-다른-업무로-확장하기) 방법을 제시합니다.

---

## 3. 빠른 시작

### 3.1 Prerequisites (MCP 사용을 위한 사전 준비)

이 에이전트의 MCP 서버는 **Node.js 기반**(`npx`)입니다. 아래 2가지만 있으면 기본 4개 MCP(Playwright / Figma / Chrome DevTools / GitHub)가 바로 동작합니다.

**필수**
- **Node.js 20.19+ / 22+** (`node -v`로 확인)
- **npm** (Node.js 설치 시 동봉)

**MCP별 추가 요구사항**

| MCP | 추가 준비 |
|---|---|
| Playwright | 최초 실행 시 브라우저 바이너리 자동 다운로드 (수백 MB, 1회) |
| Figma | `FIGMA_API_KEY` 환경변수 ([토큰 발급](https://help.figma.com/hc/en-us/articles/8085703771159)) |
| Chrome DevTools | **Google Chrome** 로컬 설치 필요 |
| GitHub | 없음. 최초 연결 시 브라우저 OAuth 창 자동 오픈 |

**선택 (AWS Labs MCP 추가 시)**

별도 추가하려는 [AWS Labs MCP 서버](https://awslabs.github.io/mcp/)는 Python 기반(`uvx`)이므로 다음이 필요합니다. 기본 구성엔 포함되어 있지 않으며, 필요할 때만 준비하세요.

1. [`uv` 설치 (Astral)](https://docs.astral.sh/uv/getting-started/installation/)
2. `uv python install 3.10` 실행
3. AWS 자격증명 구성 (`aws configure` 또는 AWS SSO)
4. `.kiro/settings/mcp.json`에 서버 추가

### 3.2 실행 절차

```bash
# 1. 이 uiux-agent/ 디렉터리를 작업할 프로젝트 루트로 이동 or 복사
#    (또는 현재 디렉터리에서 그대로 사용)

# 2. 환경변수 설정 (선택)
export FIGMA_API_KEY=...     # Figma MCP 사용 시
# GitHub MCP는 최초 연결 시 브라우저 OAuth 자동 오픈 (별도 토큰 불필요)

# 3. Kiro CLI 실행
kiro-cli

# 4. 에이전트 전환 (한 번만)
> /agent swap ui-ux-designer

# 5. 환영 메시지 확인 후, 대상 앱 정보 기입
#    .kiro/steering/product.md

# 6. 자연어로 작업 요청
> "프레임워크 감지해줘"
> "로그인 화면 분석해줘"
> "variant 3개 만들어줘"
> "접근성 체크"
> "A/B 실험으로 묶어줘"
```

---

## 4. 디렉터리 구조

```
uiux-agent/
├── AGENTS.md                           # 팀 공유 컨벤션 (Kiro 자동 로드)
├── README.md                           # 이 문서
└── .kiro/
    ├── agents/                         # Custom Agent 정의
    │   ├── ui-ux-designer.json         #   에이전트 설정 (이름·툴·리소스·훅·환영 메시지)
    │   └── prompts/
    │       └── ui-ux-designer.md       #   에이전트의 상세 프롬프트 (file:// URI로 참조)
    ├── settings/
    │   └── mcp.json                    # MCP 서버 연결 설정
    ├── steering/                       # Steering 파일 (프로젝트 규칙·배경 지식)
    │   ├── product.md                  #   ← 대상 앱 정보 기입 필수
    │   ├── tech.md                     #   기술 스택 (React/Vue 호환)
    │   ├── structure.md                #   폴더·네이밍 규칙
    │   ├── design-system.md            #   디자인 토큰 원칙
    │   ├── ui-conventions.md           #   접근성·반응형·폼 규칙
    │   ├── ab-testing.md               #   실험 플래그·이벤트 스키마
    │   └── reverse-engineering.md      #   레거시 분석 규칙
    ├── skills/                         # Agent Skills (재사용 작업 절차)
    │   ├── reverse-engineer-ui/
    │   │   ├── SKILL.md                #   프런트매터(name, description) + 절차
    │   │   └── references/             #   참조 문서 (필요 시 로드)
    │   ├── generate-variant/
    │   ├── a11y-audit/                 #   유일하게 scripts/ 포함 (axe-core 래퍼)
    │   └── create-experiment/
    └── specs/                          # Specs (기능 단위 기획 산출물)
        └── <feature>/                  #   requirements.md / design.md / tasks.md
```

> Hooks는 별도 파일이 아니라 `ui-ux-designer.json`의 `hooks` 필드에 정의됩니다 (공식 스펙).

---

## 5. Kiro 기능별 사용 방식

이 교보재에서 사용하는 Kiro 기능 6가지입니다. 각 기능이 어디에서 어떻게 쓰이고 있는지 구체적으로 확인할 수 있습니다.

### 5.1 Custom Agent — `.kiro/agents/ui-ux-designer.json`

**무엇**: 특정 역할·권한·툴 범위를 가진 AI 페르소나. `/agent swap`으로 전환.

**이 프로젝트에서의 활용**:
- UI/UX 전담 역할 정의 (외부 프롬프트 파일 `prompts/ui-ux-designer.md` 참조)
- 사용 가능 툴 지정 (`read`, `write`, `shell`, `@playwright`, `@figma`, `@chrome-devtools`, `@github`)
- 읽기 전용 툴은 승인 없이 자동 실행 (`allowedTools`)
- 쓰기 경로 제한 (`toolsSettings.write.allowedPaths`) — `src/`, `docs/`, `.kiro/specs/` 등만 허용
- 리소스 자동 주입 (`resources`) — Steering 파일과 Skill 파일을 모두 자동 로드
- 환영 메시지 (`welcomeMessage`) — 전환 직후 역할 소개 자동 출력
- Hook 포함 (`hooks.postToolUse`) — 파일 저장 시 Prettier 자동 포맷팅

**직접 확인**: `/agent swap ui-ux-designer` 실행 → 환영 메시지 관찰 → "지금 가능한 툴 뭐야?" 질문

📖 [공식 문서](https://kiro.dev/docs/cli/custom-agents/)

### 5.2 Steering — `.kiro/steering/*.md`

**무엇**: 프로젝트 규칙·배경 지식을 마크다운 파일로 저장해 에이전트 컨텍스트에 지속 주입.

**이 프로젝트에서의 활용 (7개 파일)**:

| 파일 | 역할 |
|---|---|
| `product.md` | 대상 애플리케이션 정보 (**기입 필수**) |
| `tech.md` | React/Vue 호환 기술 스택 |
| `structure.md` | 폴더·네이밍·import 규칙 |
| `design-system.md` | 디자인 토큰 원칙 |
| `ui-conventions.md` | 접근성·반응형·폼·애니메이션 규칙 |
| `ab-testing.md` | 실험 플래그 네이밍·이벤트 스키마 |
| `reverse-engineering.md` | 레거시 코드 분석 시 금지사항 |

> CLI에서는 Custom Agent 사용 시 steering이 자동 로드되지 **않으므로**, 이 에이전트는 `resources: ["file://.kiro/steering/**/*.md"]`로 명시적 포함합니다 (공식 문서 권장 방식).

**직접 확인**: "디자인 토큰 규칙 요약해줘" → `design-system.md` 내용 기반 응답 관찰

📖 [공식 문서](https://kiro.dev/docs/cli/steering/)

### 5.3 Agent Skills — `.kiro/skills/<name>/SKILL.md`

**무엇**: 재사용 가능한 작업 절차 + 스크립트·참조파일을 묶은 휴대성 있는 패키지. 오픈 표준(agentskills.io) 기반. 요청 내용이 `description`과 매칭되면 자동 활성화 (progressive disclosure — 메타데이터만 사전 로드, 본문은 필요 시 로드).

**이 프로젝트에서의 활용 (4개 스킬)**:

| 스킬 | 언제 활성화 |
|---|---|
| `reverse-engineer-ui` | "분석해줘", "리버스엔지니어링", "기존 화면 파악" 등 |
| `generate-variant` | "variant 만들어줘", "A/B 버전", "개선안", "프로토타입" 등 |
| `a11y-audit` | "접근성 체크", "WCAG", "a11y" 등 |
| `create-experiment` | "A/B 실험으로 묶어줘", "피처 플래그", "실험 배포" 등 |

각 스킬은 `SKILL.md` + `references/` 구조를 따릅니다. 스크립트는 외부 도구(예: axe-core) 래핑이 필요한 경우에만 `scripts/`에 둡니다 — 현재 프로젝트에서는 `a11y-audit`만 포함.

**직접 확인**: "로그인 화면 분석해줘" → 로그에 `[skill: reverse-engineer-ui activated]` 표시 관찰

📖 [공식 문서](https://kiro.dev/docs/cli/skills/)

### 5.4 Hooks — `ui-ux-designer.json`의 `hooks` 필드

**무엇**: 에이전트 생명주기·툴 실행 시점에 커스텀 명령을 실행해 검증·로깅·포맷팅·컨텍스트 주입 자동화.

**사용 가능한 트리거**: `agentSpawn`, `userPromptSubmit`, `preToolUse`, `postToolUse`, `stop`

**이 프로젝트에서의 활용**:
- `postToolUse` + `matcher: "fs_write"` — UI 파일(`.tsx`, `.jsx`, `.vue`) 저장 시 접근성 체크 힌트 출력

**직접 확인**: `src/*.tsx` 수정 요청 → 저장 후 로그 관찰

📖 [공식 문서](https://kiro.dev/docs/cli/hooks/)

### 5.5 MCP (Model Context Protocol) — `.kiro/settings/mcp.json`

**무엇**: 외부 도구·서비스를 Kiro에 연결해 에이전트 능력 확장. 표준 프로토콜.

**이 프로젝트에서 연결한 4개 MCP 서버**:

| 서버 | 역할 | 인증 |
|---|---|---|
| `playwright` | 브라우저 자동화 — 로그인된 화면 스냅샷·DOM 추출 | 불필요 |
| `figma` | 디자인 파일 → 코드 변환, 토큰 동기화 | `FIGMA_API_KEY` env |
| `chrome-devtools` | 성능·Lighthouse·네트워크·콘솔 분석 | 로컬 Chrome |
| `github` | PR·이슈·리뷰 관리 (Remote HTTP + OAuth) | 최초 OAuth 자동 |

에이전트 설정에 `includeMcpJson: true`를 두어 이 MCP 서버들이 자동 활성화됩니다.

**직접 확인**: `/mcp` 명령으로 현재 연결된 서버 목록 확인

📖 [공식 문서](https://kiro.dev/docs/cli/mcp/)

### 5.6 Specs — `.kiro/specs/<feature>/`

**무엇**: 기능 단위의 기획 산출물 3종(requirements / design / tasks)을 구조화해 보관. 애매한 UI 요구를 구조화된 작업으로 변환.

**이 프로젝트에서의 활용**: 새 기능·개선 작업은 Spec 먼저. 에이전트가 `.kiro/specs/<feature>/` 아래에 자동 생성.

예:
```
.kiro/specs/login-revamp/
├── requirements.md    # Given/When/Then 포맷 요구사항
├── design.md          # 컴포넌트 구조·상태 플로우·와이어프레임
└── tasks.md           # 실행 단위 태스크 리스트
```

**직접 확인**: "로그인 개선을 Spec으로 만들어줘" → 3종 파일 자동 생성

📖 [공식 문서](https://kiro.dev/docs/specs/)

### 5.7 AGENTS.md (루트) — 공유 컨벤션

**무엇**: [agents.md](https://agents.md/) 표준. 프로젝트 루트의 `AGENTS.md`는 Kiro가 자동 로드하는 팀 공유 규칙 문서.

**이 프로젝트에서의 활용**: Core Rules, Workflow, Agent 사용 방법을 간단히 기술.

---

## 6. 권장 실습 순서 (각 Kiro 기능 체험)

| 단계 | 요청 | 체험할 기능 |
|---|---|---|
| 1 | `/agent swap ui-ux-designer` | **Custom Agent** — 전환 + 환영 메시지 |
| 2 | "지금 어떤 Steering 파일이 로드돼 있어?" | **Steering** — resources 주입 확인 |
| 3 | `product.md` 채우기 | **Steering** — 배경 지식 기입 |
| 4 | "로그인 화면 분석해줘" | **Skills** — `reverse-engineer-ui` 자동 활성화 |
| 5 | "로그인 개선 Spec 만들어줘" | **Specs** — requirements/design/tasks 생성 |
| 6 | "variant 3개 만들어줘" | **Skills** — `generate-variant` 활성화 |
| 7 | 에이전트가 `.tsx` 파일 수정 후 포맷 확인 | **Hooks** — `postToolUse`로 Prettier 자동 실행 |
| 8 | "접근성 체크" | **Skills** — `a11y-audit` 활성화 |
| 9 | "라이브 URL 스크린샷 찍어줘" | **MCP** — Playwright 서버 호출 |
| 10 | "A/B 실험으로 묶어줘" | **Skills** — `create-experiment` + 이벤트 트래킹 |
| 11 | "백엔드 API 만들어줘" | **Scope 판단** — 범위 밖 거절 + 대안 제시 관찰 |

---

## 7. 다른 업무로 확장하기

이 에이전트는 UI/UX 작업 전용입니다. 다른 업무에 Kiro를 적용하려면 다음 중 하나 이상을 추가하세요.

### 7.1 별도 Custom Agent 추가
`.kiro/agents/<agent-name>.json` 파일을 만들어 역할·툴·권한 범위를 분리합니다.

예:
- `backend-developer.json` — API·비즈니스 로직 전담
- `infra-provisioner.json` — IaC·배포 전담
- `data-engineer.json` — 데이터 파이프라인 전담

> `/agent create <name>` 명령으로 대화형 생성도 가능.

### 7.2 해당 도메인용 Steering 추가
`.kiro/steering/<name>.md` 마크다운 파일을 추가해 새 도메인 규칙을 주입합니다.

예:
- `api-standards.md` — REST/GraphQL 규칙
- `database-conventions.md` — 스키마·마이그레이션 규칙
- `security-policies.md` — 인증·인가·암호화

### 7.3 해당 작업용 Skill 추가
`.kiro/skills/<skill-name>/SKILL.md` (frontmatter: `name`, `description`) 형식으로 작업 절차를 패키지화.

예:
- `api-endpoint-scaffold/` — REST 엔드포인트 스캐폴딩
- `db-migration/` — 마이그레이션 파일 생성
- `security-audit/` — 취약점 스캔

### 7.4 MCP 서버 추가
`.kiro/settings/mcp.json`에 서버를 추가해 에이전트 능력 확장.

예:
- AWS Documentation MCP (AWS 공식 문서 검색)
- PostgreSQL MCP (DB 직접 조회)
- Slack MCP (팀 알림)

---

## 8. 내재화 체크리스트

- [ ] Custom Agent로 전환하고 기본 에이전트와의 차이를 설명할 수 있다
- [ ] Steering 파일이 agent의 `resources`에 포함되는 방식을 이해한다
- [ ] Skills가 Custom Agent와 어떻게 다른지 설명할 수 있다 (재사용·휴대성·스크립트 포함)
- [ ] MCP 서버를 하나 추가하고 `/mcp`로 연결을 확인할 수 있다
- [ ] Hook 한 개를 추가해 원하는 이벤트 시점에 동작시킬 수 있다
- [ ] Spec 3종(requirements/design/tasks)을 작성해본다
- [ ] 범위 밖 요청을 받았을 때 새 에이전트·Steering·Skill을 어디에 어떻게 추가하는지 안다
- [ ] `welcomeMessage`, `prompt file://`, `toolsSettings.write.allowedPaths` 등 공식 스펙 필드의 역할을 설명할 수 있다

---

## 9. 참고 자료

- **📘 [Kiro 기능 상세 설명 문서 (KIRO-FEATURES.md)](./KIRO-FEATURES.md)** — 이 에이전트에서 사용한 Kiro 기능들을 상세히 설명한 브리핑 자료
- [Kiro CLI Docs](https://kiro.dev/docs/cli/)
- [Custom Agents Configuration Reference](https://kiro.dev/docs/cli/custom-agents/configuration-reference/)
- [Steering](https://kiro.dev/docs/cli/steering/)
- [Agent Skills](https://kiro.dev/docs/cli/skills/) · [Agent Skills Spec](https://agentskills.io/specification)
- [Hooks](https://kiro.dev/docs/cli/hooks/)
- [MCP](https://kiro.dev/docs/cli/mcp/)
- [Specs](https://kiro.dev/docs/specs/)
- [AGENTS.md Standard](https://agents.md/)
