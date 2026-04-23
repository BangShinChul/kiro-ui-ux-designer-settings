# UI Conventions

## 접근성 (WCAG 2.1 AA 필수)
- 모든 interactive 요소에 명확한 라벨 (aria-label 또는 visible text)
- 키보드 네비게이션: Tab 순서, focus-visible 스타일
- 색 대비: 본문 4.5:1, 큰 텍스트 3:1
- 이미지 `alt`, 장식용은 `alt=""` 또는 `aria-hidden`
- 폼: label-input 연결, 에러는 `aria-describedby`

## 반응형
- 모바일 퍼스트
- 브레이크포인트: sm(640) / md(768) / lg(1024) / xl(1280) / 2xl(1536)
- 터치 타겟 최소 44x44px

## 애니메이션
- `prefers-reduced-motion` 존중
- 기본 duration 150~250ms, easing은 ease-out 계열

## 폼
- React: react-hook-form + zod 우선
- Vue: VeeValidate + zod 또는 Pinia 폼 스토어
- 제출 중 버튼 disabled + 로딩 표시

## 에러 UI
- Toast (전역) + inline (필드별) 병행
- 네트워크 에러는 재시도 버튼 제공

## 프레임워크별 주의
- React: `key` prop에 index 사용 금지 (안정 ID)
- Vue: `v-for`에 `:key` 필수, `v-if` + `v-for` 동시 사용 금지
