#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="105"
SKILL_SLUG="ctr-software-dev-outsourcing"
REPO_URL="https://github.com/vbc-official/ctr-software-dev-outsourcing.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Thông tin Chủ đầu tư & Nhà thầu IT" "Tên pháp nhân, MST, người đại diện, đầu mối Quản lý dự án (PM) hai bên."
  printf '  - %s: %s\n' "Phạm vi công việc (SOW / SRS)" "Danh sách tính năng, nền tảng (Web/iOS/Android), tài liệu đặc tả yêu cầu kỹ thuật."
  printf '  - %s: %s\n' "Lộ trình & Mốc bàn giao (Milestones)" "Giai đoạn UI/UX, Backend/Frontend, UAT, Go-live và thời gian mỗi giai đoạn."
  printf '  - %s: %s\n' "Cơ chế thanh toán theo Milestone" "Tỷ lệ tạm ứng, thanh toán theo từng đợt nghiệm thu và giữ lại bảo hành (nếu có)."
  printf '  - %s: %s\n' "Chính sách IP & Bảo hành" "Chuyển giao 100% mã nguồn hay giữ lại Core framework; thời gian bảo hành lỗi (3-12 tháng)."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Hợp đồng phát triển phần mềm đầy đủ điều khoản IP, UAT, CR và bảo hành."
  printf '%s\n' "2. [ ] Phụ lục Phạm vi công việc (SOW) và lộ trình thanh toán theo Milestone."
  printf '%s\n' "3. [ ] Bảng phân loại mức độ lỗi và cam kết thời gian xử lý trong thời gian bảo hành."
  printf '%s\n' "4. [ ] Danh mục tài sản mã nguồn và tài liệu bàn giao khi kết thúc hợp đồng."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
