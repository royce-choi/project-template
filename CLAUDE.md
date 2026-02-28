# CLAUDE.md — {{PROJECT_NAME}}

이 파일은 Claude Code가 참조하는 프로젝트 컨텍스트입니다.
모든 GitHub Actions 워크플로우에서 자동으로 읽힙니다.

## 프로젝트 개요

{{PROJECT_DESCRIPTION}}

- **Repo**: `royce-choi/{{REPO_NAME}}`
- **기본 브랜치**: `develop` (default), `main` (production)
- **언어**: {{LANGUAGES}}

## 코딩 컨벤션

### 일반
- 들여쓰기: 스페이스 2칸 (YAML, JSON, TS), 4칸 (Python)
- 파일 끝에 빈 줄 1개
- 줄 길이: 100자 이내 권장
- UTF-8 인코딩, LF 줄바꿈

### 커밋 메시지
- Conventional Commits 형식: `type(scope): description`
- 타입: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `ci`
- 한글 또는 영어, 일관성 유지
- 예시: `feat(auth): 소셜 로그인 추가`

### 브랜치 전략

```
main (production)
  ↑ develop에서만 머지 (squash merge)
develop (default)
  ↑ feature/fix 브랜치에서 머지
feature/*, fix/*
  ↑ develop에서 분기
```

- **main**: 프로덕션 배포 브랜치. develop에서만 머지한다. 직접 push 금지.
- **develop**: 개발 기본 브랜치. 모든 feature/fix PR의 타겟.
- **feature/fix**: develop에서 분기하여 작업 후 develop으로 PR.

### 브랜치 명명
- `feature/<이슈번호>-<설명>` (예: `feature/12-add-login`)
- `fix/<이슈번호>-<설명>`
- `chore/<설명>`
- `release/<버전>` (develop → main 머지 시)

## PR 리뷰 기준

Claude가 PR 리뷰 시 다음을 확인:

1. **정확성**: 로직 오류, 엣지 케이스 누락
2. **보안**: 인젝션, 인증/인가 누락, 시크릿 노출
3. **성능**: 불필요한 반복, N+1 쿼리, 메모리 누수
4. **가독성**: 네이밍, 함수 크기, 중복 코드
5. **테스트**: 새 기능에 대한 테스트 존재 여부

### 리뷰 코멘트 형식
- 심각도 표시: `[critical]`, `[suggestion]`, `[nit]`
- 구체적 개선안 포함
- 한글로 작성

## 계획 작성 기준

Claude가 이슈 분석 후 계획 작성 시:

1. **문제 분석**: 이슈의 핵심 요구사항 정리
2. **영향 범위**: 변경이 필요한 파일/모듈 목록
3. **구현 단계**: 번호가 매겨진 단계별 계획
4. **대안 검토**: 고려한 다른 접근 방식과 선택 이유
5. **테스트 계획**: 검증 방법
6. **예상 위험**: 잠재적 문제와 완화 방안

## 프로젝트 구조

```
{{REPO_NAME}}/
├── CLAUDE.md              # Claude 컨텍스트 (이 파일)
├── .github/
│   └── workflows/         # GitHub Actions
│       ├── claude-plan.yml
│       ├── claude-implement.yml
│       ├── claude-review.yml
│       ├── claude-interactive.yml
│       ├── auto-merge.yml
│       └── project-sync.yml
├── src/                   # 소스 코드
├── tests/                 # 테스트
└── docs/                  # 문서
```

## 워크플로우 라벨

| 라벨 | 색상 | 용도 |
|------|------|------|
| `plan-request` | `#0E8A16` | Claude 계획 트리거 |
| `auto-implement` | `#1D76DB` | Claude 구현 트리거 |
| `approved` | `#0E8A16` | 자동 머지 트리거 |
| `needs-feedback` | `#FBCA04` | 사람 피드백 대기 |
| `P0-긴급` | `#B60205` | 프로덕션 장애 등 |
| `P1-높음` | `#D93F0B` | 높은 우선순위 |
| `P2-보통` | `#FBCA04` | 일반 작업 |

---

## 프로젝트별 컨텍스트

<!-- 이 섹션은 각 프로젝트에서 수동으로 채워주세요 -->
<!-- 예: API 엔드포인트 목록, DB 스키마, 외부 연동 정보 등 -->
