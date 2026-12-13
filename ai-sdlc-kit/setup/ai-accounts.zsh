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
  AI_DELEGATE=personal CLAUDE_CONFIG_DIR="$HOME/.claude-personal" claude "$@"
}

# Gõ nhầm `claude` trần: nhắc dùng đúng lệnh (bỏ dòng dưới nếu không muốn).
claude() { if [ -n "${CLAUDE_CONFIG_DIR:-}" ]; then command claude "$@"; else echo "Dùng 'cld' (SHBVN) hoặc 'cldx' (cá nhân)." >&2; return 1; fi; }
