# ai-accounts.zsh — nạp từ ~/.zshrc. Hai thế giới tách biệt:
#   cld   = SHBVN (công ty)  → Claude Max.  Không uỷ thác ra ngoài.
#   cldx  = cá nhân          → Claude Ultra + Google Ultra (agy) qua `ask-ai`.
#   agyx  = cá nhân, khi Claude hết hạn mức → Antigravity CLI, nối tiếp ngữ cảnh.
# "Repo công ty" được quyết định ở MỘT chỗ: lệnh ai-is-company (đọc ~/.config/ai-accounts.conf).
[ -f "$HOME/.config/ai-accounts.conf" ] && . "$HOME/.config/ai-accounts.conf"
export SHBVN_ROOT SHBVN_REMOTE_PATTERN

# 0 = công ty · 1 = cá nhân · 2 = không xác định được (coi như bị chặn với lệnh cá nhân)
_ai_where() { "$HOME/.local/bin/ai-is-company" "$PWD"; }

cld() {
  _ai_where; local w=$?
  if [ $w -ne 0 ]; then
    echo "cld: thư mục này không phải repo SHBVN (theo ~/.config/ai-accounts.conf). Dự án cá nhân dùng 'cldx'." >&2; return 1
  fi
  env -u AI_DELEGATE CLAUDE_CONFIG_DIR="$HOME/.claude-shbvn" claude "$@"
}

cldx() {
  _ai_where; local w=$?
  if [ $w -ne 1 ]; then
    echo "cldx: đây là repo SHBVN hoặc chưa xác định được (mã $w). Không dùng tài khoản cá nhân cho code công ty — dùng 'cld'." >&2; return 1
  fi
  env AI_DELEGATE=personal CLAUDE_CONFIG_DIR="$HOME/.claude-personal" claude "$@"
}

# agyx            → gom ngữ cảnh từ phiên Claude Code gần nhất của repo rồi mở agy làm tiếp
# agyx --fresh    → mở agy không kèm ngữ cảnh
# Đặt AGY_CLAUDE_MODEL="<tên từ agy models>" để mặc định dùng model Claude trong gói Google Ultra.
agyx() {
  _ai_where; local w=$?
  if [ $w -ne 1 ]; then
    echo "agyx: đây là repo SHBVN hoặc chưa xác định được (mã $w). Không dùng tài khoản Google cá nhân cho code công ty." >&2; return 1
  fi
  local m="${AGY_CLAUDE_MODEL:-}"
  if [ "${1:-}" = "--fresh" ]; then
    shift; if [ -n "$m" ]; then agy --model "$m" "$@"; else agy "$@"; fi; return
  fi
  local ctx; ctx=$("$HOME/.local/bin/ai-handoff" --print) || return 1
  # Ngữ cảnh đi thẳng trong prompt (không bắt agy phải đọc file trong .git). agy: cờ phải đứng TRƯỚC -i.
  local p="$ctx

---
Hãy tóm tắt trong 5 dòng: việc đang làm dở là gì và bước tiếp theo. Chờ tôi xác nhận trước khi sửa file."
  if [ -n "$m" ]; then agy --model "$m" "$@" -i "$p"; else agy "$@" -i "$p"; fi
}

# Gõ `claude` trần để mở phiên: nhắc dùng đúng lệnh. Các lệnh bảo trì vẫn chạy bình thường.
claude() {
  if [ -n "${CLAUDE_CONFIG_DIR:-}" ]; then command claude "$@"; return; fi
  case "${1:-}" in
    update|doctor|install|--version|-v|--help|-h) command claude "$@";;
    *) echo "Dùng 'cld' (SHBVN) hoặc 'cldx' (cá nhân). (Bỏ qua kiểm tra: 'command claude ...')" >&2; return 1;;
  esac
}
