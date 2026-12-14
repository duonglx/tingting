# ai-accounts.zsh — nạp từ ~/.zshrc. Bạn tự chọn tài khoản bằng lệnh gõ; không có kiểm tra thư mục nào.
#   clds  = Claude Code, tài khoản công ty (SHBVN)
#   cldx  = Claude Code, tài khoản cá nhân (XOM); Claude tự đẩy việc đọc sang Google Ultra qua `ask-ai`
#   agyx  = Antigravity CLI (Google Ultra), nối tiếp ngữ cảnh của phiên Claude Code gần nhất trong repo
clds() { CLAUDE_CONFIG_DIR="$HOME/.claude-shbvn" command claude "$@"; }
cldx() { CLAUDE_CONFIG_DIR="$HOME/.claude-personal" command claude "$@"; }

# agyx            → gom ngữ cảnh rồi mở agy làm tiếp
# agyx --fresh    → mở agy không kèm ngữ cảnh
# Đặt AGY_CLAUDE_MODEL="<tên từ agy models>" để mặc định dùng model Claude trong gói Google Ultra.
agyx() {
  local m="${AGY_CLAUDE_MODEL:-}"
  if [ "${1:-}" = "--fresh" ]; then
    shift; if [ -n "$m" ]; then agy --model "$m" "$@"; else agy "$@"; fi; return
  fi
  local ctx; ctx=$("$HOME/.local/bin/ai-handoff" --print) || return 1
  # Ngữ cảnh đi thẳng trong prompt. agy: mọi cờ phải đứng TRƯỚC -i.
  local p="$ctx

---
Hãy tóm tắt trong 5 dòng: việc đang làm dở là gì và bước tiếp theo. Chờ tôi xác nhận trước khi sửa file."
  if [ -n "$m" ]; then agy --model "$m" "$@" -i "$p"; else agy "$@" -i "$p"; fi
}
