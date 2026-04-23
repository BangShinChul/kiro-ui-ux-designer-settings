# Kiro 기능 개요 — UI/UX Designer 에이전트 구성 사례

이 문서는 **UI/UX Designer 에이전트**(`uiux-agent/`)를 통해 Kiro CLI의 주요 기능들을 어떻게 활용했는지 설명합니다. 고객사 브리핑용 자료로, 각 기능의 개념과 실제 적용 사례를 함께 제시합니다.

---

## 목차

1. [전체 구성 개요](#1-전체-구성-개요)
2. [Custom Agent](#2-custom-agent)
3. [Steering](#3-steering)
4. [Agent Skills](#4-agent-skills)
5. [Hooks](#5-hooks)
6. [MCP (Model Context Protocol)](#6-mcp-model-context-protocol)
7. [Specs](#7-specs)
8. [AGENTS.md](#8-agentsmd)
9. [기능 간 상호작용](#9-기능-간-상호작용)
10. [요약 비교표](#10-요약-비교표)

---

## 1. 전체 구성 개요

이 에이전트는 Kiro CLI의 6개 핵심 기능을 **UI/UX 개선 업무** 시나리오에 맞춰 조합한 구성입니다.

```
┌─────────────────────────────────────────────────────────────┐
│                    사용자 (자연어 요청)                       │
└─────────────────────────────┬───────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│         Custom Agent: ui-ux-designer                         │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  Prompt (file://)  ←  역할·원칙·작업 흐름              │ │
│  │  Welcome Message   ←  전환 시 자동 인사                │ │
│  │  Tools + Allowed   ←  사용 가능 툴·승인 불필요 목록    │ │
│  │  toolsSettings     ←  쓰기 경로 제한                   │ │
│  │  Hooks             ←  이벤트 기반 자동 동작            │ │
│  └────────────────────────────────────────────────────────┘ │
│         │                    │                    │          │
│    Resources 로드        MCP 연결           Skills 활성화    │
│         ↓                    ↓                    ↓          │
│  ┌────────────┐    ┌──────────────────┐   ┌──────────────┐  │
│  │ Steering   │    │ MCP Servers      │   │ Agent Skills │  │
│  │ (7 files)  │    │ (Playwright,     │   │ (4 skills)   │  │
│  │            │    │  Figma,          │   │              │  │
│  │ 팀 규칙·   │    │  Chrome DevTools,│   │ 작업 절차    │  │
│  │ 배경 지식  │    │  GitHub)         │   │ + 스크립트   │  │
│  └────────────┘    └──────────────────┘   └──────────────┘  │
│                              │                               │
│                         Specs 생성                           │
│                              ↓                               │
│                  .kiro/specs/<feature>/                      │
│                  requirements.md / design.md / tasks.md      │
└─────────────────────────────────────────────────────────────┘
```

**설계 원칙**
- Custom Agent 하나로 통합 → 사용자는 한 번만 `/agent swap`
- 내부에서 Skills가 요청에 따라 자동 활성화 → 사용자는 자연어로 말하면 됨
- 도메인별 규칙은 Steering에 외부화 → 에이전트 코드 수정 없이 규칙 업데이트
- 외부 능력은 MCP로 확장 → 브라우저 자동화, Figma, 성능 분석 등

---

## 2. Custom Agent

### 개념

특정 작업에 특화된 AI 페르소나를 정의하는 기능. 툴 접근 권한, 리소스, 컨텍스트, 시스템 프롬프트를 한 JSON 파일에 캡슐화.

**왜 필요한가**
- 기본 에이전트는 모든 작업에 대응하지만 매번 승인 요청으로 흐름 끊김
- 커스텀 에이전트는 **사전 승인된 툴**로 작업 속도 향상
- **역할·권한 범위 고정**으로 의도치 않은 작업 방지
- **팀 공유** 가능 (버전 관리)

### 이 프로젝트에서의 활용

파일: `.kiro/agents/ui-ux-designer.json`

```json
{
  "name": "ui-ux-designer",
  "description": "웹 프론트엔드 UI/UX 개선 전담 (React/Vue)...",
  "prompt": "file://./prompts/ui-ux-designer.md",
  "tools": ["read", "write", "shell", "@playwright", "@figma", "@chrome-devtools", "@github"],
  "allowedTools": ["read", "@playwright", "@chrome-devtools"],
  "toolsSettings": {
    "write": {
      "allowedPaths": ["src/**", "docs/**", ".kiro/specs/**", ...]
    }
  },
  "resources": [
    "file://AGENTS.md",
    "file://.kiro/steering/**/*.md",
    "skill://.kiro/skills/*/SKILL.md"
  ],
  "hooks": { "postToolUse": [...] },
  "includeMcpJson": true,
  "welcomeMessage": "👋 안녕하세요, UI/UX Designer 에이전트입니다..."
}
```

**핵심 설계 포인트**

| 필드 | 역할 | 이 프로젝트의 선택 |
|---|---|---|
| `prompt` | 시스템 프롬프트 | 외부 마크다운 파일로 분리 (`file://`), 버전 관리 용이 |
| `tools` | 사용 가능 툴 | 4개 MCP + 기본 3개 (read/write/shell) |
| `allowedTools` | 승인 없이 실행 | 읽기·브라우저·DevTools만 자동 승인 (쓰기는 확인) |
| `toolsSettings.write.allowedPaths` | 쓰기 경로 제한 | UI 관련 경로만 수정 가능, 타 영역 보호 |
| `resources` | 자동 로드 컨텍스트 | Steering 7개 + Skills 4개 자동 주입 |
| `welcomeMessage` | 전환 시 인사 | 역할·사용법·시작 체크 안내 자동 출력 |
| `hooks` | 이벤트 자동화 | UI 파일 저장 시 접근성 체크 힌트 |
| `includeMcpJson` | MCP 설정 상속 | `.kiro/settings/mcp.json` 자동 포함 |

### 사용 경험

```bash
> /agent swap ui-ux-designer
✔ Choose one of the following agents · ui-ux-designer

👋 안녕하세요, UI/UX Designer 에이전트입니다.

담당 업무
- 기존 화면·코드 분석 (reverse-engineer-ui)
- 개선안 Spec 작성 (.kiro/specs/)
...

[ui-ux-designer] >
```

이후 세션 내내 UI/UX 컨텍스트 유지, Skills 자동 활성화, 범위 밖 요청은 자동 거절·대안 제시.

📖 [공식 문서](https://kiro.dev/docs/cli/custom-agents/)

---

## 3. Steering

### 개념

프로젝트 규칙·배경 지식을 마크다운 파일로 저장해 에이전트 컨텍스트에 지속 주입하는 기능. 매번 "우리 팀은 이렇게 한다"를 설명할 필요 없음.

**왜 필요한가**
- 코드 스타일·아키텍처·디자인 시스템 등을 매 대화마다 설명하는 건 비효율적
- Steering 파일은 한 번 작성하면 모든 세션에 자동 적용
- 팀원 간 일관성 확보 (같은 규칙, 같은 결과)

### 이 프로젝트에서의 활용

`.kiro/steering/` 아래 **7개 파일** 배치:

| 파일 | 역할 | 비고 |
|---|---|---|
| `product.md` | 대상 앱 정보 (이름, 사용자, KPI, 페인포인트) | **고객사가 기입 필수** |
| `tech.md` | React/Vue 호환 기술 스택 | 프로젝트 자동 감지 규칙 포함 |
| `structure.md` | 폴더·네이밍·import 규칙 | |
| `design-system.md` | 토큰 원칙 (컬러/타이포/스페이싱) | 하드코딩 금지 |
| `ui-conventions.md` | 접근성·반응형·폼·애니메이션 | WCAG 2.1 AA 기준 |
| `ab-testing.md` | 플래그 네이밍·이벤트 스키마 | 실험 작업 시 참조 |
| `reverse-engineering.md` | 레거시 분석 시 금지사항 | `legacy/` 수정 금지 등 |

### 중요 포인트: CLI에서의 Steering 로딩 방식

Kiro CLI의 공식 문서에 따르면:
> Custom agent 사용 시 steering 파일은 **자동으로 포함되지 않음**. `resources` 필드에 명시적으로 추가해야 함.

그래서 이 에이전트 설정에 다음이 포함되어 있습니다:
```json
"resources": [
  "file://.kiro/steering/**/*.md"
]
```

이렇게 하면 모든 Steering 파일이 에이전트 시작 시 컨텍스트에 로드됩니다.

### Steering 파일 예시 (`design-system.md` 일부)

```markdown
# Design System

## 토큰 원칙
- 컬러/타이포/스페이싱/반경/섀도우는 토큰만 사용, 하드코딩 금지
- 토큰 파일 위치 (프로젝트에서 감지):
  - Tailwind: tailwind.config.{js,ts} 의 theme.extend
  - CSS 변수: src/styles/tokens/*.css 또는 :root 정의
  ...
```

📖 [공식 문서](https://kiro.dev/docs/cli/steering/)

---

## 4. Agent Skills

### 개념

재사용 가능한 **작업 절차 + 스크립트 + 참조 파일**을 묶은 휴대성 있는 패키지. 오픈 표준([agentskills.io](https://agentskills.io)) 기반이라 다른 AI 도구와 호환.

**진행 방식: Progressive Disclosure**
1. 에이전트 시작 시: 스킬 메타데이터(`name`, `description`)만 로드
2. 사용자 요청이 `description`과 매칭: 전체 `SKILL.md` 로드
3. SKILL.md가 특정 파일 참조: 그때 reference/script 로드

이 방식으로 컨텍스트 낭비 없이 확장성 확보.

### 이 프로젝트에서의 활용

`.kiro/skills/` 아래 **4개 스킬** 배치:

| 스킬 | 활성화 트리거 (예) | 포함 자료 |
|---|---|---|
| `reverse-engineer-ui` | "분석해줘", "리버스엔지니어링", "기존 화면 파악" | `references/analysis-template.md` (분석 리포트 템플릿) |
| `generate-variant` | "variant 만들어줘", "A/B 버전", "프로토타입" | `references/variant-react.tsx.tmpl`, `variant-vue.vue.tmpl` |
| `a11y-audit` | "접근성 체크", "WCAG", "a11y" | `references/wcag-checklist.md`, `report-template.md`, `scripts/run-axe.sh` |
| `create-experiment` | "A/B 실험으로 묶어줘", "피처 플래그" | (SKILL.md만 — 에이전트가 직접 코드 생성) |

### Skill 구성 원칙 (이 프로젝트의 선택)

**스크립트 최소화 방침**
- 원칙: 에이전트가 기본 툴(read/write/grep/glob)로 수행 가능한 작업은 **스크립트로 만들지 않음**
- 예외: **외부 도구(CLI)를 래핑**하는 경우에만 스크립트 유지 (예: `axe-core` 실행)

왜 이렇게 했나:
- 공식 CLI Skills 예시 구조(`SKILL.md` + `references/`)와 일치
- 에이전트가 프로젝트 관행에 맞춰 유연하게 작업 (하드코딩된 sed/grep 스크립트보다 적응력 ↑)
- 유지보수 부담 감소 (스크립트 = 추가 유지 비용)
- 이식성 향상 (bash 가정 없음, 다른 OS·환경 대응)

**포함한 스크립트: `a11y-audit/scripts/run-axe.sh`**
```bash
#!/usr/bin/env bash
# Run axe-core accessibility audit against a live URL
npx --yes --no-install @axe-core/cli "$URL" --exit 2>/dev/null \
  || npx --yes @axe-core/cli "$URL" --exit
```
- `axe-core` CLI 외부 도구 래핑 → 결정적(deterministic) 작업, 스크립트 가치 있음
- `--no-install` 우선 → 프로젝트에 이미 설치된 경우 빠른 실행
- 실패 시 설치 fallback

### Skill 구조 예시 (`generate-variant/`)

```
generate-variant/
├── SKILL.md                    # 필수 (frontmatter + 절차)
└── references/
    ├── variant-react.tsx.tmpl  # React 템플릿
    └── variant-vue.vue.tmpl    # Vue 템플릿
```

### SKILL.md 예시

```markdown
---
name: generate-variant
description: Generate multiple UI variants (A/B/C) of a screen or component for experiments. Supports React and Vue. Use when user asks for variant, 프로토타입, A/B 버전, 여러 안, 개선안.
---

# Generate Variant

## 절차
1. 프레임워크 확인: React(.tsx/.jsx) or Vue(.vue)
2. 기준 컴포넌트 경로 확인
3. variant 디렉터리 생성: src/experiments/<flag-name>/{a,b,c}/
4. 각 variant 파일 작성 (references/variant-*.tmpl 참고, 플레이스홀더 치환)
...
```

### Skills vs Custom Agent 차이

| 관점 | Custom Agent | Skills |
|---|---|---|
| 단위 | 세션 전체 페르소나 | 단일 작업 절차 |
| 활성화 | 수동 `/agent swap` | 요청 매칭 시 자동 |
| 표준 | Kiro 고유 | 오픈 표준 (타 도구 호환) |
| 공유성 | 프로젝트 내 | 패키지 단위 배포 가능 |

**조합 원리**: 하나의 에이전트가 여러 Skill을 상황에 따라 자동 활성화 → 사용자 경험은 "에이전트 1개", 내부는 역할 분리.

📖 [공식 문서](https://kiro.dev/docs/cli/skills/)

---

## 5. Hooks

> ⚠️ **중요: Kiro에는 두 종류의 Hooks가 있습니다.**
>
> | 종류 | 문서 | 정의 위치 | 트리거 | 이 에이전트 포함 여부 |
> |---|---|---|---|---|
> | **CLI Hooks** | [docs/cli/hooks](https://kiro.dev/docs/cli/hooks/) | 에이전트 JSON의 `hooks` 필드 | 에이전트 생명주기·툴 실행 시점 | ✅ 1개 구성 (`postToolUse`) |
> | **IDE Hooks** | [docs/hooks](https://kiro.dev/docs/hooks/) | IDE UI (Agent Hooks 패널) | 파일 저장·생성·삭제, spec 태스크 등 IDE 이벤트 | ❌ 이 리포지토리엔 없음 |
>
> **이 문서의 아래 내용은 CLI Hooks를 다룹니다.** Kiro IDE 사용자는 별도 섹션([5.3 Kiro IDE 사용자를 위한 안내](#53-kiro-ide-사용자를-위한-안내)) 참고.

### 5.1 개념 (CLI Hooks)

에이전트 생명주기·툴 실행 시점에 **커스텀 명령을 자동 실행**하는 메커니즘. 검증·로깅·포맷팅·컨텍스트 주입 자동화.

**지원하는 트리거 (5종)**

| 트리거 | 시점 | 용도 |
|---|---|---|
| `agentSpawn` | 에이전트 활성화 시 | 초기 상태 로드 (예: `git status`) |
| `userPromptSubmit` | 사용자 프롬프트 전송 시 | 컨텍스트 주입 (예: `ls -la`) |
| `preToolUse` | 툴 실행 전 | 검증·차단 (exit 2로 block 가능) |
| `postToolUse` | 툴 실행 후 | 포맷팅·알림 |
| `stop` | 응답 종료 시 | 후처리 (예: 테스트 실행) |

### 5.2 이 프로젝트에서의 활용 (CLI Hooks)

**파일 저장 시 Prettier 자동 포맷팅** — `.tsx`, `.jsx`, `.ts`, `.js`, `.vue`, `.css`, `.scss`, `.json`, `.md` 파일이 수정되면 자동으로 Prettier 실행:

```json
"hooks": {
  "postToolUse": [
    {
      "matcher": "fs_write",
      "command": "node -e \"let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{try{const e=JSON.parse(d);const p=e.tool_input?.path||'';if(/\\.(tsx|jsx|ts|js|vue|css|scss|json|md)$/.test(p)){require('child_process').execSync('npx --yes --no-install prettier --write '+JSON.stringify(p),{stdio:'ignore'});}}catch(_){}})\"",
      "timeout_ms": 15000
    }
  ]
}
```

**동작 방식**
1. 에이전트가 파일 수정(`fs_write`) 툴 사용
2. Hook이 STDIN으로 이벤트 JSON 수신 → `tool_input.path` 추출
3. 대상 확장자인 경우 `npx prettier --write <파일>` 실행 (프로젝트에 설치된 Prettier 사용, 없으면 스킵)
4. 에이전트가 작성한 코드가 즉시 팀 포맷 스타일에 맞게 정리됨

**왜 이 방식인가**
- 사용자가 명령을 추가로 입력할 필요 없음
- 리뷰어가 포맷 이슈 지적할 필요 없음
- 팀 전체가 동일한 스타일 유지
- `--no-install`로 Prettier 없는 환경에선 조용히 스킵 (에러 없음)

### 5.3 Kiro IDE 사용자를 위한 안내

Kiro IDE를 사용하는 경우 위 CLI Hooks는 **동작하지 않습니다**. IDE는 별도의 Hook 시스템(Agent Hooks 패널)을 사용하기 때문입니다.

**IDE에서 동일한 효과를 얻으려면**

1. IDE에서 `Cmd/Ctrl + Shift + P` → `Kiro: Open Kiro Hook UI` 실행
2. `+` 버튼 → **Manually create a hook**
3. 다음 설정:
   - **Title**: `Auto Prettier Format`
   - **Event**: `File Save`
   - **File pattern**: `**/*.{tsx,jsx,ts,js,vue,css,scss,json,md}`
   - **Action**: `Run Command`
   - **Command**: `npx --yes --no-install prettier --write ${file}`
4. **Create Hook** 클릭

IDE Hooks는 **IDE별 설정으로 저장**되므로 리포지토리의 `.kiro/agents/*.json`에는 포함되지 않습니다. 필요 시 각 개발자가 IDE UI에서 직접 설정해야 합니다.

**그 외 IDE에서 유용한 Hook 아이디어**

| 이벤트 | 액션 | 용도 |
|---|---|---|
| File Save (`.tsx`, `.vue`) | Ask Kiro: "a11y-audit 스킬로 이 파일 검토해줘" | 파일 저장 시 접근성 즉시 체크 |
| File Create (`.spec.ts`) | Run Command: `npm test -- <file>` | 테스트 파일 생성 시 자동 실행 |
| Post Tool Use (`write`) | Run Command: `eslint --fix <file>` | 코드 수정 후 린트 자동 수정 |

> 📖 IDE Hooks 공식 문서: https://kiro.dev/docs/hooks/

### 5.4 CLI Hooks 활용 아이디어 (다른 예시)

- `preToolUse` + `matcher: "execute_bash"` — 위험한 명령(`rm -rf` 등) 차단 (exit 2)
- `preToolUse` + `matcher: "use_aws"` — AWS CLI 호출 감사 로그 (별도 파일에 기록)
- `stop` — 응답 종료 후 유닛 테스트 자동 실행

📖 [공식 문서 (CLI Hooks)](https://kiro.dev/docs/cli/hooks/) · [공식 문서 (IDE Hooks)](https://kiro.dev/docs/hooks/)

---

## 6. MCP (Model Context Protocol)

### 개념

에이전트에 외부 도구·서비스를 연결하는 **표준 프로토콜**. AI 에이전트 업계 표준 (Anthropic 주도).

**왜 필요한가**
- 에이전트 자체만으로는 파일 읽기·코드 작성 정도만 가능
- MCP 서버를 연결하면 브라우저 자동화, 디자인 툴, 클라우드 서비스 등 **능력 확장**
- 표준 프로토콜이라 여러 AI 도구(Kiro, Claude, Cursor 등) 간 **공유** 가능

### 이 프로젝트에서의 활용

파일: `.kiro/settings/mcp.json`

**연결된 4개 MCP 서버**

| 서버 | 역할 | 인증 방식 | 공식 레포 |
|---|---|---|---|
| `playwright` | 브라우저 자동화 (로그인 화면 캡처·DOM 추출) | 없음 | [microsoft/playwright-mcp](https://github.com/microsoft/playwright-mcp) |
| `figma` | 디자인 파일 → 코드 변환, 토큰 동기화 | `FIGMA_API_KEY` | [GLips/Figma-Context-MCP](https://github.com/GLips/Figma-Context-MCP) |
| `chrome-devtools` | 성능·Lighthouse·네트워크·콘솔 분석 | 로컬 Chrome | [ChromeDevTools/chrome-devtools-mcp](https://github.com/ChromeDevTools/chrome-devtools-mcp) |
| `github` | PR·이슈·리뷰 (Remote HTTP + OAuth) | OAuth 자동 | [github/github-mcp-server](https://github.com/github/github-mcp-server) |

### 실제 설정 (`.kiro/settings/mcp.json`)

```json
{
  "mcpServers": {
    "playwright": {
      "command": "npx",
      "args": ["@playwright/mcp@latest"]
    },
    "figma": {
      "command": "npx",
      "args": ["-y", "figma-developer-mcp", "--stdio"],
      "env": { "FIGMA_API_KEY": "${FIGMA_API_KEY}" }
    },
    "chrome-devtools": {
      "command": "npx",
      "args": ["chrome-devtools-mcp@latest"]
    },
    "github": {
      "type": "http",
      "url": "https://api.githubcopilot.com/mcp/",
      "oauth": {
        "redirectUri": "127.0.0.1:8080",
        "oauthScopes": ["repo", "read:org", "read:user"]
      }
    }
  }
}
```

### 설계 근거

- **npx 기반** 4개 선택 → 별도 설치 불필요, Node.js만 있으면 즉시 동작
- **OAuth 우선** (GitHub) → PAT 수동 발급·관리 부담 제거
- **env로 시크릿 분리** (Figma) → 설정 파일에 키 노출 방지

### MCP 전송 방식

- `stdio`: 로컬 프로세스 표준 입출력 (Playwright, Figma, Chrome DevTools)
- `http`: Remote HTTP 서버 (GitHub) → 원격 호스팅, 업데이트 자동

### Kiro의 MCP 확장

Kiro는 **AWS Labs MCP 서버 카탈로그**(https://awslabs.github.io/mcp/)도 지원합니다. AWS 운영이 필요한 경우 `uvx` 기반 서버를 추가하면 됩니다 (Python + uv 필요).

📖 [공식 문서](https://kiro.dev/docs/cli/mcp/)

---

## 7. Specs

### 개념

기능 단위 기획을 **3종 마크다운**(requirements / design / tasks)으로 구조화하는 방식. 애매한 요구사항을 실행 가능한 태스크로 변환.

**왜 필요한가**
- UI 요구사항은 자주 "대시보드 좀 개선해봐" 식의 모호한 형태
- Specs로 요구사항·설계·태스크를 분리하면 팀 커뮤니케이션 명확
- 에이전트가 단계별로 따라가며 작업 진행

### 3종 파일 구조

```
.kiro/specs/login-revamp/
├── requirements.md   # Given/When/Then 포맷 요구사항
├── design.md         # 컴포넌트 구조, 데이터 플로우, 와이어프레임
└── tasks.md          # 실행 가능한 작업 리스트 (체크박스)
```

### 이 프로젝트에서의 활용

- 새 화면·기능 개선 시 Spec 먼저 생성하도록 에이전트 지침에 명시
- `toolsSettings.write.allowedPaths`에 `.kiro/specs/**` 포함 → 에이전트가 Spec 파일 자유롭게 생성·수정
- AGENTS.md, steering의 `structure.md`에서 `.kiro/specs/<name>/` 위치 명시

### 사용 경험

```
> 로그인 화면 개선을 Spec으로 만들어줘

[에이전트가 다음 파일 자동 생성]
.kiro/specs/login-revamp/requirements.md  → 요구사항 정리
.kiro/specs/login-revamp/design.md        → 설계 초안
.kiro/specs/login-revamp/tasks.md         → 실행 태스크 리스트
```

📖 [공식 문서](https://kiro.dev/docs/specs/)

---

## 8. AGENTS.md

### 개념

[agents.md](https://agents.md/) 표준을 따르는 **프로젝트 공유 컨벤션 문서**. 루트의 `AGENTS.md`는 Kiro가 자동 로드.

**Steering과의 차이**
- Steering: Kiro 고유, `.kiro/steering/` 아래 여러 파일, 토픽별 분리
- AGENTS.md: 오픈 표준, 프로젝트 루트 1개 파일, 필수 규칙 요약

### 이 프로젝트에서의 활용

파일: `uiux-agent/AGENTS.md`

```markdown
# Project Conventions (UI/UX Improvement)

## 이 에이전트의 적용 범위
- 대상: 웹 프론트엔드 UI/UX 개선 작업
- 프레임워크: React (17/18/19) / Vue (2.7/3)
- 제외: 백엔드, 인프라, DB 등

## Core Rules
- 모든 UI 작업은 design-system 토큰만 사용
- 새 화면/기능은 `.kiro/specs/<name>/`에 Spec 먼저
- 접근성 WCAG 2.1 AA 필수
- legacy/ 는 분석만, 수정 금지
...
```

Steering보다 **요약된 핵심 규칙**만 담아 팀원이 빠르게 훑을 수 있게 구성.

📖 [공식 문서 (kiro)](https://kiro.dev/docs/cli/steering/#agentsmd) · [AGENTS.md 표준](https://agents.md/)

---

## 9. 기능 간 상호작용

### 요청 처리 흐름 예시

사용자 요청: **"로그인 화면 분석하고 접근성 문제 있으면 리포트 만들어줘"**

```
1. [Custom Agent] ui-ux-designer 세션
   ↓ (resources로 자동 로드됨)
2. [Steering] reverse-engineering.md
   → "legacy/ 는 수정 금지, docs/analysis/에 저장"
3. [Steering] ui-conventions.md
   → "WCAG 2.1 AA 필수, 키보드 네비 체크"
   ↓ (description 매칭)
4. [Skill] reverse-engineer-ui 자동 활성화
   → 절차: 프레임워크 감지 → DOM 수집 → 분석
   ↓ (해당 절차가 스크립트 호출)
5. [MCP] playwright로 로그인 화면 스크린샷 + DOM 추출
6. [MCP] chrome-devtools로 Lighthouse 실행
   ↓ (다음 요청 매칭)
7. [Skill] a11y-audit 자동 활성화
   → axe-core 실행 → WCAG 체크리스트 대조
   ↓
8. [Spec 후보] .kiro/specs/login-revamp/ 생성 제안
   ↓
9. [Hook postToolUse] 저장된 리포트 파일에 대해 힌트 출력
```

→ 사용자는 **"자연어 한 번"**으로 여러 Kiro 기능이 유기적으로 협업한 결과를 받음.

### 기능 간 데이터 흐름

| 기능 | 입력 | 출력 | 다음 기능에 전달 |
|---|---|---|---|
| Custom Agent | 사용자 요청 | 툴 선택·실행 | Skills 선택 |
| Steering | 컨텍스트 | 규칙·배경 지식 | 에이전트 판단 기준 |
| Skills | 요청 매칭 | 작업 절차 | 스크립트·MCP 호출 |
| MCP | 툴 호출 | 외부 데이터 | Skills의 다음 단계 |
| Hooks | 이벤트 | 부수 효과 | 사용자에게 표시 |
| Specs | 요구사항 | 문서 3종 | 후속 에이전트/사람 |

---

## 10. 요약 비교표

| 기능 | 주된 용도 | 설정 위치 | 자동/수동 | 이 프로젝트 적용 수 |
|---|---|---|---|---|
| **Custom Agent** | 역할·권한·툴 범위 정의 | `.kiro/agents/*.json` | `/agent swap`으로 전환 | 1개 |
| **Steering** | 프로젝트 규칙 주입 | `.kiro/steering/*.md` | resources 로드 시 자동 | 7개 |
| **Skills** | 작업 절차 재사용 | `.kiro/skills/<name>/SKILL.md` | 요청 매칭 시 자동 | 4개 |
| **Hooks** | 이벤트 기반 자동화 | 에이전트 JSON 내부 | 트리거 시 자동 | 1개 (postToolUse) |
| **MCP** | 외부 툴 연결 | `.kiro/settings/mcp.json` | `/mcp`로 확인 | 4개 서버 |
| **Specs** | 기획 문서화 | `.kiro/specs/<feature>/` | 에이전트가 생성 | 사용자 요청 시 |
| **AGENTS.md** | 팀 공유 컨벤션 | 프로젝트 루트 | 자동 로드 | 1개 |

---

## 부록: 고객사가 다른 업무로 확장할 때

이 에이전트는 UI/UX 전용입니다. 다른 업무(백엔드, 인프라, DB 등)에 Kiro를 적용하려면:

1. **별도 Custom Agent 생성**: `.kiro/agents/<name>.json`
   - 예: `backend-developer.json`, `infra-provisioner.json`
2. **해당 도메인 Steering 추가**: `.kiro/steering/<topic>.md`
   - 예: `api-standards.md`, `security-policies.md`
3. **해당 작업 Skill 추가**: `.kiro/skills/<name>/SKILL.md`
   - 예: `api-scaffold/`, `db-migration/`
4. **필요한 MCP 서버 추가**: `.kiro/settings/mcp.json`
   - 예: AWS Documentation MCP, PostgreSQL MCP

각 레이어가 **독립적으로 확장 가능**한 것이 Kiro 구성의 강점입니다.

---

## 참고 자료

- [Kiro CLI 공식 문서](https://kiro.dev/docs/cli/)
- [Custom Agents Configuration Reference](https://kiro.dev/docs/cli/custom-agents/configuration-reference/)
- [Steering](https://kiro.dev/docs/cli/steering/)
- [Agent Skills](https://kiro.dev/docs/cli/skills/) · [Agent Skills 표준](https://agentskills.io/specification)
- [Hooks](https://kiro.dev/docs/cli/hooks/)
- [MCP](https://kiro.dev/docs/cli/mcp/)
- [Specs](https://kiro.dev/docs/specs/)
- [AGENTS.md 표준](https://agents.md/)
- [AWS Labs MCP Servers 카탈로그](https://awslabs.github.io/mcp/)
