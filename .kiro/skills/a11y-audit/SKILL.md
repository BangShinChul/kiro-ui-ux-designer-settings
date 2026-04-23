---
name: a11y-audit
description: Audit UI files or live pages for WCAG 2.1 AA compliance using axe-core. Works with React and Vue. Use when reviewing accessibility, before PRs, or when user mentions a11y, 접근성, WCAG.
---

# Accessibility Audit

## 절차
1. **대상 확인**: 파일 경로 / 빌드된 페이지 URL / Storybook URL
2. **감사 실행**
   - 라이브 URL: `scripts/run-axe.sh <url>` 실행 (axe-core CLI 래핑)
   - 정적 파일: 프레임워크에 따라 ESLint 플러그인 직접 실행
     - React: `npx --no-install eslint --plugin jsx-a11y <path>`
     - Vue: `npx --no-install eslint --plugin vuejs-accessibility <path>`
3. **결과 분류**: critical / serious / moderate / minor
4. **WCAG 매핑**: `references/wcag-checklist.md` 기준으로 보완 제안
5. **리포트 작성**: `references/report-template.md` 포맷으로 `docs/a11y-reports/<name>.md` 저장

## 스크립트 vs 직접 실행
- `scripts/run-axe.sh` — 라이브 URL 대상 **외부 도구(axe-core CLI) 래핑** 용도로 유지
- 정적 파일 분석은 에이전트가 ESLint 플러그인을 직접 호출 (프로젝트 관행에 맞춤)

## 금지
- 코드 직접 수정 금지, 리포트·제안만 작성
