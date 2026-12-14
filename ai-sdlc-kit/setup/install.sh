#!/usr/bin/env bash
# Cài trên máy Mac: lệnh cld / cldx / agyx, ask-ai, ai-handoff, ai-is-company, quy tắc uỷ thác cho tài khoản cá nhân.
# Chạy:  SHBVN_ROOT=~/duong-dan/chua-repo-cong-ty bash setup/install.sh
#        (thêm SHBVN_REMOTE_PATTERN='gitlab\.shinhan|shbvn' nếu muốn nhận diện cả theo git remote)
#        (SHBVN_ROOT=none nếu máy này không có repo công ty)
# Chạy lại nhiều lần được.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
rc="${ZSHRC:-$HOME/.zshrc}"
shb="${SHBVN_ROOT:-}"
[ -n "$shb" ] || { echo "LỖI: phải đặt SHBVN_ROOT (thư mục chứa mọi repo công ty), hoặc SHBVN_ROOT=none." >&2; exit 1; }
if [ "$shb" != none ]; then
  shb=$(cd "$shb" 2>/dev/null && pwd -P) || { echo "LỖI: thư mục SHBVN_ROOT không tồn tại: ${SHBVN_ROOT}. Tạo thư mục và chuyển repo công ty vào trước." >&2; exit 1; }
fi
pat="${SHBVN_REMOTE_PATTERN:-}"
case "$shb$pat" in *"'"*) echo "LỖI: đường dẫn/regex không được chứa dấu nháy đơn." >&2; exit 1;; esac

mkdir -p "$HOME/.local/bin" "$HOME/.config" "$HOME/.claude-shbvn" "$HOME/.claude-personal"
for f in ask-ai ai-handoff ai-is-company; do install -m 755 "$here/../delegate/$f" "$HOME/.local/bin/$f"; done
printf "# Do setup/install.sh tạo. Sửa rồi mở terminal mới.\nSHBVN_ROOT='%s'\nSHBVN_REMOTE_PATTERN='%s'\n" "$shb" "$pat" > "$HOME/.config/ai-accounts.conf"
install -m 644 "$here/ai-accounts.zsh" "$HOME/.config/ai-accounts.zsh"

line='[ -f "$HOME/.config/ai-accounts.zsh" ] && source "$HOME/.config/ai-accounts.zsh"'
grep -qF 'ai-accounts.zsh' "$rc" 2>/dev/null || printf '\n# AI accounts (cld / cldx)\nexport PATH="$HOME/.local/bin:$PATH"\n%s\n' "$line" >> "$rc"

mem="$HOME/.claude-personal/CLAUDE.md"
if ! grep -qF 'ask-ai gemini' "$mem" 2>/dev/null; then
  if [ -s "$mem" ]; then echo >> "$mem"; fi
  cat "$here/personal-CLAUDE.md" >> "$mem"
fi

cat <<MSG
Xong. Repo công ty: $shb${pat:+  (và git remote khớp: $pat)}
Làm tiếp theo INSTALL.md từ Bước 4 (mở terminal mới).
MSG
