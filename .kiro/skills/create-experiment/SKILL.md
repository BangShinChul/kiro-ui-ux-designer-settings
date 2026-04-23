---
name: create-experiment
description: Wrap UI variants with feature flags and event tracking for A/B test. Works with React and Vue. Use when launching experiment, 실험 배포, 피처 플래그 추가, A/B 래핑.
---

# Create Experiment

## 절차
1. **프레임워크 확인** (React/Vue)
2. **variant 경로 확인**: `src/experiments/<flag-name>/{a,b,c}/` 가 이미 존재해야 함 (없으면 generate-variant 먼저)
3. **useExperiment 훅/컴포저블 생성**: `src/lib/experiments/useExperiment.ts`
   - 반환 타입: `'a' | 'b' | 'c' | 'control'`
   - 플래그 제공자(LaunchDarkly / Unleash / Optimizely)는 TODO 주석으로 표기
   - mount 시 `track('exposure', { experiment_id, variant })` 호출
4. **analytics 스텁 생성** (없을 때만): `src/lib/analytics/index.ts`
   - `track(event, props)` 함수로 GA4/Amplitude/Mixpanel 연동 지점 마련
5. **호출처에서 분기 적용**
   ```tsx
   const variant = useExperiment('exp_login_sso_v2');
   const Component = {
     a: lazy(() => import('@/experiments/exp_login_sso_v2/a/Login')),
     b: lazy(() => import('@/experiments/exp_login_sso_v2/b/Login')),
     control: LoginOriginal
   }[variant];
   ```
6. **이벤트 트래킹 포인트 삽입** (steering/ab-testing.md 스키마 준수)
   - 최소: `exposure`, `conversion` 2종
7. **실험 문서화**: `.kiro/specs/experiments/<flag-name>/hypothesis.md` 생성
   - 가설(Given/When/Then), 성공 지표(primary/secondary), 트래픽 분배, 기간, 종료 조건

## 체크
- 플래그 네이밍: `exp_<area>_<feature>_<variant>` (steering/ab-testing.md)
- 이벤트 스키마: `{event, experiment_id, variant, user_id, timestamp, properties}`
- control은 기존 컴포넌트 유지 (수정 금지)
