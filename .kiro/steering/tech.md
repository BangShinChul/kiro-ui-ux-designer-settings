# Tech Stack (Framework Agnostic)

## 감지 규칙
세션 시작 시 `package.json` → 파일 확장자 순으로 감지:
- React: `react` in deps, `.tsx/.jsx`, Next.js(`next`)
- Vue: `vue` in deps, `.vue`, Nuxt(`nuxt`)

## React 기본
- 버전: 17/18/19 모두 호환, 프로젝트 버전 준수
- 컴포넌트: 함수형 + Hooks (Class 컴포넌트 신규 생성 금지)
- 언어: TypeScript 우선, 없으면 JS
- 상태: 프로젝트 관행 따름 (Redux Toolkit / Zustand / TanStack Query / Context)
- 라우팅: React Router / Next.js App Router
- 테스트: Vitest + Testing Library

## Vue 기본
- 버전: 2.7 (Composition API 지원) / 3.x
- 컴포넌트: SFC(.vue) + `<script setup>` 우선 (Options API는 레거시만)
- 언어: TypeScript 우선
- 상태: Pinia (Vuex는 레거시만)
- 라우팅: Vue Router / Nuxt
- 테스트: Vitest + Vue Test Utils

## 공통
- 패키지 매니저: 프로젝트 lockfile 기준 (pnpm / yarn / npm)
- 빌드: Vite 우선, webpack 프로젝트는 유지
- 린트: ESLint + Prettier, 프로젝트 설정 준수
- 스타일링: 프로젝트 관행 따름 (Tailwind / CSS Modules / styled-components / scoped CSS)
