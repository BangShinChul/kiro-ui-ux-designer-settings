# Design System

## 토큰 원칙
- 컬러/타이포/스페이싱/반경/섀도우는 토큰만 사용, 하드코딩 금지
- 토큰 파일 위치 (프로젝트에서 감지):
  - Tailwind: `tailwind.config.{js,ts}` 의 `theme.extend`
  - CSS 변수: `src/styles/tokens/*.css` 또는 `:root` 정의
  - JS/TS: `src/styles/tokens/*.{ts,js}`

## 기본 스케일 (없으면 이 값으로 시작)
- 컬러: primary / neutral / success / warning / danger (각 50~900 단계)
- 타이포: 8단계 (xs, sm, base, md, lg, xl, 2xl, 3xl)
- 스페이싱: 4px 베이스, 0.5 / 1 / 2 / 3 / 4 / 6 / 8 / 12 / 16
- 반경: none / sm / md / lg / full
- 섀도우: none / sm / md / lg

## 컴포넌트 규칙
- primitive(Button, Input, Text 등)는 `src/components/ui/`
- 없으면 추가 후 토큰 기반으로 작성
- 직접 style 속성 사용 금지, 동적 값은 CSS 변수로
