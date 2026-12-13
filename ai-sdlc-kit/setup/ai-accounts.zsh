# ai-accounts.zsh — nạp từ ~/.zshrc. Hai lệnh, hai thế giới tách biệt:
#   cld   = SHBVN (công ty)  → Claude Max.  Không uỷ thác ra ngoài.
#   cldx  = cá nhân          → Claude Ultra + Google Ultra (agy) qua `ask-ai`.
# Mọi repo công ty phải nằm dưới $SHBVN_ROOT. Sửa đường dẫn cho đúng máy bạn.
: "${SHBVN_ROOT:=$HOME/work/shbvn}"
export SHBVN_ROOT

_ai_in_shbvn() { case "$PWD/" in "$SHBVN_ROOT"/*) return 0;; esac; return 1; }

cld() {
  if ! _ai_in_shbvn; then
    echo "cld: thư mục này không nằm dưới $SHBVN_ROOT. Dự án cá nhân dùng 'cldx'." >&2; return 1
  fi
  env -u AI_DELEGATE CLAUDE_CONFIG_DIR="$HOME/.claude-shbvn" claude "$@"
}

cldx() {
  if _ai_in_shbvn; then
    echo "cldx: đây là repo SHBVN. Không dùng tài khoản cá nhân cho code công ty — dùng 'cld'." >&2; return 1
  fi
  env AI_DELEGATE=personal CLAUDE_CONFIG_DIR="$HOME/.claude-personal" claude "$@"
}

# agyx = đường dự phòng cho dự án CÁ NHÂN khi Claude chạm giới hạn: làm tiếp trong Antigravity CLI
# (gói Google Ultra). Mặc định dùng model Claude trong gói Ultra nếu đã đặt AGY_CLAUDE_MODEL
# (lấy tên chính xác bằng `agy models`), nếu không thì dùng model mặc định của agy.
#   agyx            → gom ngữ cảnh từ phiên Claude Code gần nhất rồi mở agy làm tiếp
#   agyx --fresh    → mở agy không kèm ngữ cảnh
agyx() {
  if _ai_in_shbvn; then echo "agyx: đây là repo SHBVN. Không dùng tài khoản Google cá nhân cho code công ty." >&2; return 1; fi
  local m=""; [ -n "${AGY_CLAUDE_MODEL:-}" ] && m="$AGY_CLAUDE_MODEL"
  if [ "${1:-}" = "--fresh" ]; then shift; if [ -n "$m" ]; then agy --model "$m" "$@"; else agy "$@"; fi; return; fi
  local h; h=$(CLAUDE_CONFIG_DIR="$HOME/.claude-personal" ai-handoff) || return 1
  echo "Ngữ cảnh: $h (xem lại nếu có bí mật trước khi tiếp tục)" >&2
  local p="Đọc file $h rồi tóm tắt trong 5 dòng: việc đang làm dở là gì và bước tiếp theo. Chờ tôi xác nhận trước khi sửa file."
  if [ -n "$m" ]; then agy --model "$m" "$@" -i "$p"; else agy "$@" -i "$p"; fi
}

# Gõ nhầm `claude` trần: nhắc dùng đúng lệnh (bỏ dòng dưới nếu không muốn).
claude() { if [ -n "${CLAUDE_CONFIG_DIR:-}" ]; then command claude "$@"; else echo "Dùng 'cld' (SHBVN) hoặc 'cldx' (cá nhân)." >&2; return 1; fi; }
