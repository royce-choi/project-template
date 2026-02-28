#!/bin/bash
set -euo pipefail

# ============================================
# 프로젝트 초기화 스크립트
# 템플릿에서 새 프로젝트 생성 후 실행
# ============================================

echo "🚀 프로젝트 초기화를 시작합니다."
echo ""

# --- 1. 플레이스홀더 입력 ---
read -rp "프로젝트 이름 (예: payment-service): " PROJECT_NAME
read -rp "한줄 설명 (예: 결제/정산 서비스): " PROJECT_DESCRIPTION
read -rp "GitHub 레포 이름 (예: payment-service): " REPO_NAME
read -rp "주요 언어 (예: Python, TypeScript): " LANGUAGES
read -rp "GitHub Projects 보드 번호 (기본값: 1): " PROJECT_NUM
PROJECT_NUM="${PROJECT_NUM:-1}"

echo ""
echo "입력 확인:"
echo "  프로젝트: $PROJECT_NAME"
echo "  설명: $PROJECT_DESCRIPTION"
echo "  레포: $REPO_NAME"
echo "  언어: $LANGUAGES"
echo ""
read -rp "진행하시겠습니까? (y/N): " CONFIRM
if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
  echo "취소되었습니다."
  exit 0
fi

# --- 2. CLAUDE.md 플레이스홀더 치환 ---
echo ""
echo "📝 CLAUDE.md 플레이스홀더 치환 중..."
sed -i '' "s/{{PROJECT_NAME}}/$PROJECT_NAME/g" CLAUDE.md
sed -i '' "s/{{PROJECT_DESCRIPTION}}/$PROJECT_DESCRIPTION/g" CLAUDE.md
sed -i '' "s/{{REPO_NAME}}/$REPO_NAME/g" CLAUDE.md
sed -i '' "s/{{LANGUAGES}}/$LANGUAGES/g" CLAUDE.md
# project-sync.yml PROJECT_NUM 치환
if [ -f ".github/workflows/project-sync.yml" ]; then
  sed -i '' "s/{{PROJECT_NUM}}/$PROJECT_NUM/g" .github/workflows/project-sync.yml
fi
echo "  ✅ CLAUDE.md + project-sync.yml 치환 완료"

# --- 3. 디렉토리 생성 ---
echo ""
echo "📁 디렉토리 생성 중..."
mkdir -p src tests docs
touch src/.gitkeep tests/.gitkeep docs/.gitkeep
echo "  ✅ src/, tests/, docs/ 생성 완료"

# --- 4. 라벨 생성 ---
echo ""
echo "🏷️  라벨 생성 중..."
REPO_FULL="royce-choi/$REPO_NAME"

# 자동화 라벨 4개
gh label create "plan-request" --color "0E8A16" --description "Claude 계획 트리거" --repo "$REPO_FULL" 2>/dev/null || echo "  ⚠️  plan-request 이미 존재"
gh label create "auto-implement" --color "1D76DB" --description "Claude 구현 트리거" --repo "$REPO_FULL" 2>/dev/null || echo "  ⚠️  auto-implement 이미 존재"
gh label create "approved" --color "0E8A16" --description "자동 머지 트리거" --repo "$REPO_FULL" 2>/dev/null || echo "  ⚠️  approved 이미 존재"
gh label create "needs-feedback" --color "FBCA04" --description "사람 피드백 대기" --repo "$REPO_FULL" 2>/dev/null || echo "  ⚠️  needs-feedback 이미 존재"

# 우선순위 라벨 3개
gh label create "P0-긴급" --color "B60205" --description "프로덕션 장애 등" --repo "$REPO_FULL" 2>/dev/null || echo "  ⚠️  P0-긴급 이미 존재"
gh label create "P1-높음" --color "D93F0B" --description "높은 우선순위" --repo "$REPO_FULL" 2>/dev/null || echo "  ⚠️  P1-높음 이미 존재"
gh label create "P2-보통" --color "FBCA04" --description "일반 작업" --repo "$REPO_FULL" 2>/dev/null || echo "  ⚠️  P2-보통 이미 존재"

echo "  ✅ 라벨 7개 생성 완료"

# --- 5. develop 브랜치 생성 + default branch 설정 ---
echo ""
echo "🌿 develop 브랜치 설정 중..."

# 현재 브랜치가 main인지 확인
CURRENT_BRANCH=$(git branch --show-current)
if [[ "$CURRENT_BRANCH" != "main" ]]; then
  git checkout -b main 2>/dev/null || git checkout main
fi

# develop 브랜치 생성
git checkout -b develop 2>/dev/null || git checkout develop

# remote에 push
git push -u origin main 2>/dev/null || true
git push -u origin develop 2>/dev/null || true

# default branch를 develop으로 설정
gh repo edit "$REPO_FULL" --default-branch develop 2>/dev/null || echo "  ⚠️  default branch 설정 실패 (수동 설정 필요)"

echo "  ✅ develop 브랜치 생성 및 default branch 설정 완료"

# --- 6. Secrets 안내 ---
echo ""
echo "============================================"
echo "⚠️  수동 설정이 필요합니다:"
echo "============================================"
echo ""
echo "1. GitHub Secrets 등록 (Settings → Secrets and variables → Actions):"
echo "   - CLAUDE_CODE_OAUTH_TOKEN: Claude Code OAuth 토큰"
echo "   - PAT_TOKEN: GitHub Personal Access Token (repo, project 스코프)"
echo ""
echo "3. GitHub 설정:"
echo "   - Settings → General → Pull Requests → 'Allow squash merging' 체크"
echo "   - Settings → Branches → Branch protection rule 추가 (선택)"
echo ""

# --- 7. 자기 자신 삭제 옵션 ---
echo ""
read -rp "setup-project.sh를 삭제하시겠습니까? (y/N): " DELETE_SELF
if [[ "$DELETE_SELF" == "y" || "$DELETE_SELF" == "Y" ]]; then
  rm -- "$0"
  echo "  ✅ setup-project.sh 삭제 완료"
else
  echo "  ℹ️  setup-project.sh 유지 (필요 없으면 수동 삭제하세요)"
fi

echo ""
echo "🎉 프로젝트 초기화 완료!"
echo "  다음 단계: Secrets 등록 → 이슈 생성 → Claude 워크플로우 테스트"
