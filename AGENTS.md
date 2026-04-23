# Project Conventions (UI/UX Improvement)

## 이 에이전트의 적용 범위
- **대상**: 웹 프론트엔드 UI/UX 개선 작업
- **도메인**: 무관 (CRM, 어드민, 포털, 대시보드, 커머스 등 모두 가능)
- **프레임워크**: React (17/18/19) / Vue (2.7/3)
- **제외**: 백엔드, 인프라, DB, 보안 감사, ML 등 → 별도 에이전트/Steering/Skill 필요

## 감지 규칙
- `package.json` → 파일 확장자 순
  - React 시그널: `react`, `.jsx/.tsx`, `next`
  - Vue 시그널: `vue`, `.vue`, `nuxt`

## Core Rules
- 모든 UI 작업은 design-system 토큰만 사용 (하드코딩 금지)
- 새 화면/기능은 `.kiro/specs/<name>/` 에 Spec 먼저 작성
- 접근성 WCAG 2.1 AA 필수
- `legacy/` 디렉터리는 분석만, 수정 금지
- A/B 실험은 `ab-testing.md` 스키마 엄수
- PII/민감 데이터는 플레이스홀더로 치환

## Workflow
Spec → (분석) → variant 생성 → a11y 감사 → 실험 래핑 → PR

## Agent
UI/UX 작업은 `/agent swap ui-ux-designer` 후 진행.
범위 밖 작업은 별도 에이전트 생성 권장 (README.md "다른 업무로 확장하기" 참고).
