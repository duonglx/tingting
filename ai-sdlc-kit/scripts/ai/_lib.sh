#!/usr/bin/env bash
# Thư viện chung. Đổi lệnh model qua biến môi trường -> không khóa vào CLI nào.
set -euo pipefail
unset ANTHROPIC_API_KEY OPENAI_API_KEY  # D9: luôn dùng hạn mức gói, không tính tiền API
ROOT="$(git rev-parse --show-toplevel)"
REPO="$(basename "$ROOT")"
REVIEW_WT="${REVIEW_WT:-$ROOT/../$REPO-review}"
BASE="${BASE:-main}"

# Codex: read-only sandbox, chạy trong thư mục chỉ định, prompt từ stdin, ghi câu trả lời cuối ra file.
# Kiểm tra cờ với: codex exec --help
codex_run() {  # $1=workdir $2=outfile ; prompt qua stdin
  ${CODEX_CMD:-codex exec --sandbox read-only} -C "$1" -o "$2" -
}

# Gemini: mặc định Antigravity CLI (gói Ultra cá nhân). Nếu dùng API key: GEMINI_CMD="gemini -p"
# Kiểm tra chế độ headless với: agy --help
gemini_run() { # $1=workdir $2=outfile $3=prompt
  ( cd "$1" && ${GEMINI_CMD:-agy -p} "$3" ) > "$2"
}

# Worktree detached tại một commit để reviewer đọc, không đụng cây Driver đang sửa.
review_worktree() { # $1=ref
  if [ -d "$REVIEW_WT" ]; then git -C "$REVIEW_WT" checkout -q --detach "$1"
  else git worktree add -q --detach "$REVIEW_WT" "$1"; fi
  mkdir -p "$REVIEW_WT/.ai-tmp"
}

plan_section() { # $1=Mx -> in đoạn của milestone trong plan.md
  awk -v m="## $1 " 'index($0,m)==1{p=1;print;next} /^## M[0-9]+ /{p=0} p' "$ROOT/docs/plan.md"
}
