# A/B Testing Rules

## 플래그 네이밍
`exp_<area>_<feature>_<variant>` (예: `exp_login_sso_v2`)

## 이벤트 스키마
```json
{
  "event": "<snake_case_name>",
  "experiment_id": "<flag-name>",
  "variant": "a|b|c|control",
  "user_id": "<hash>",
  "timestamp": "<ISO8601>",
  "properties": { }
}
```

## 브랜치 전략
`variant/<flag-name>/<a|b|c>`

## 구현 패턴
- React: `useExperiment('exp_xxx')` 훅으로 variant 반환
- Vue: `useExperiment('exp_xxx')` composable로 variant 반환
- 둘 다 variant별 컴포넌트를 lazy import

## 최소 기준
- 실험 기간 2주 이상
- 통계 유의성 p < 0.05
- 가설·지표를 `.kiro/specs/experiments/<name>/` 에 사전 문서화

## 필수 문서
- 가설 (Given/When/Then)
- 성공 지표 (primary/secondary)
- 트래픽 분배 비율
- 종료 조건
