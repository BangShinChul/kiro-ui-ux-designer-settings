---
name: reverse-engineer-ui
description: Analyze existing frontend code (React/Vue) or live URL to extract components, data flow, design tokens, and improvement points. Use for legacy analysis, 리버스엔지니어링, 기존 화면 분석, 코드 구조 파악.
---

# Reverse Engineer UI

## 절차
1. **프레임워크 감지**: `package.json` dependencies → 확장자 스캔 (`.tsx/.jsx` → React, `.vue` → Vue)
2. **대상 수집**
   - 소스 코드: `src/`, `components/` 등 스캔 (`grep`, `glob` 툴)
   - 라이브 URL: Playwright MCP로 DOM 스냅샷·스크린샷 캡처
3. **구조 분석**
   - 컴포넌트 트리, props/state, 의존성 관계
   - 라우팅·화면 전환 조건
   - 데이터 플로우 (API 호출, 상태관리)
4. **디자인 토큰 추출**
   - CSS/스타일 파일을 `grep`으로 스캔해 다음 빈도 집계:
     - 컬러: `#[0-9a-fA-F]{3,8}`, `rgba?\([^)]+\)`
     - 폰트 크기: `font-size:\s*[0-9.]+(px|rem|em)`
     - 스페이싱: `(padding|margin)(-top|-right|-bottom|-left)?:\s*[0-9.]+(px|rem|em)`
   - 빈도순 상위 값을 `references/analysis-template.md`의 "디자인 토큰 추출" 표에 기록
5. **리포트 작성**: `references/analysis-template.md` 포맷으로 `docs/analysis/<target>.md` 저장

## 프레임워크별 분석 포인트
- React: Hooks 사용 패턴, 상태관리(Context/Redux/Zustand), memo·useMemo 활용도
- Vue: Options vs Composition API, Pinia vs Vuex, v-model 패턴

## 금지
- 대상 코드 수정 금지 (읽기·분석만)
- `legacy/` 하위는 특히 수정 금지 (steering/reverse-engineering.md 참고)
