# Project Structure

## 폴더 구조 (프레임워크 공통)
- `src/components/` — 재사용 컴포넌트 (primitive/composite)
- `src/pages/` or `src/app/` or `src/views/` — 페이지/화면
- `src/experiments/` — A/B variant 전용
- `src/lib/` or `src/utils/` — 유틸·헬퍼
- `src/styles/tokens/` — 디자인 토큰
- `src/lib/analytics/` — 이벤트 트래킹
- `prototypes/` — 프로토타입 임시 작업 공간
- `docs/analysis/` — 리버스엔지니어링 산출물
- `docs/a11y-reports/` — 접근성 감사 리포트
- `legacy/` — 분석만, 수정 금지

## 네이밍
- React: 컴포넌트 PascalCase (`UserCard.tsx`), 훅 camelCase (`useUser.ts`)
- Vue: 컴포넌트 PascalCase (`UserCard.vue`), composable camelCase (`useUser.ts`)
- 공통: CSS/SCSS 파일은 컴포넌트와 동일 이름

## Import 순서
1. 외부 라이브러리
2. 내부 절대경로 (`@/components`, `~/components` 등 프로젝트 설정 따름)
3. 상대경로
4. 타입, 스타일
