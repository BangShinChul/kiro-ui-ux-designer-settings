---
name: generate-variant
description: Generate multiple UI variants (A/B/C) of a screen or component for experiments. Supports React and Vue. Use when user asks for variant, 프로토타입, A/B 버전, 여러 안, 개선안.
---

# Generate Variant

## 절차
1. **프레임워크 확인**: `.tsx/.jsx` → React, `.vue` → Vue
2. **기준 컴포넌트 경로 확인** (예: `src/components/LoginForm.tsx`)
3. **variant 디렉터리 생성**: `src/experiments/<flag-name>/{a,b,c}/`
4. **각 variant 파일 작성**
   - React: `references/variant-react.tsx.tmpl` 을 참고해 `<ComponentName>.tsx` 생성
   - Vue: `references/variant-vue.vue.tmpl` 을 참고해 `<ComponentName>.vue` 생성
   - 템플릿의 `__NAME__`, `__VARIANT__`, `__FLAG__` 플레이스홀더를 실제 값으로 치환
5. **구현 원칙**
   - 기준 컴포넌트와 **동일한 props/interface** 유지 (내부 구현·레이아웃만 변경)
   - design-system 토큰만 사용 (하드코딩 금지, steering/design-system.md 참고)
   - 접근성 기본 준수 (이후 a11y-audit로 재검증)
6. **병렬 생성**: 한 번 요청에 A/B/C 동시 작성

## 프레임워크별 템플릿
- `references/variant-react.tsx.tmpl` — 함수형 + Hooks + TypeScript
- `references/variant-vue.vue.tmpl` — Composition API + `<script setup>`
