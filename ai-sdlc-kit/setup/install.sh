#!/usr/bin/env bash
# Cài trên máy Mac: lệnh clds / cldx / agyx, ask-ai, ai-handoff, quy tắc uỷ thác cho tài khoản cá nhân.
# Chạy: bash setup/install.sh        (chạy lại nhiều lần được)
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
rc="${ZSHRC:-$HOME/.zshrc}"
mkdir -p "$HOME/.local/bin" "$HOME/.config" "$HOME/.claude-shbvn" "$HOME/.claude-personal"
for f in ask-ai ai-handoff; do install -m 755 "$here/../delegate/$f" "$HOME/.local/bin/$f"; done
install -m 644 "$here/ai-accounts.zsh" "$HOME/.config/ai-accounts.zsh"

line='[ -f "$HOME/.config/ai-accounts.zsh" ] && source "$HOME/.config/ai-accounts.zsh"'
grep -qF 'ai-accounts.zsh' "$rc" 2>/dev/null || printf '\n# AI accounts (clds / cldx / agyx)\nexport PATH="$HOME/.local/bin:$PATH"\n%s\n' "$line" >> "$rc"

mem="$HOME/.claude-personal/CLAUDE.md"
if ! grep -qF 'ask-ai gemini' "$mem" 2>/dev/null; then
  if [ -s "$mem" ]; then echo >> "$mem"; fi
  cat "$here/personal-CLAUDE.md" >> "$mem"
fi
echo "Xong. Mở terminal mới rồi làm tiếp theo INSTALL.md từ Bước 3."
