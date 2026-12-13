#!/usr/bin/env bash
# Cài trên máy Mac: lệnh cld/cldx, ask-ai, quy tắc uỷ thác cho tài khoản cá nhân.
# Chạy: SHBVN_ROOT=~/duong-dan/repo-cong-ty bash setup/install.sh     (chạy lại nhiều lần được)
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
shb="${SHBVN_ROOT:-$HOME/work/shbvn}"
rc="${ZSHRC:-$HOME/.zshrc}"
mkdir -p "$HOME/.local/bin" "$HOME/.config" "$HOME/.claude-shbvn" "$HOME/.claude-personal"

install -m 755 "$here/../delegate/ask.sh" "$HOME/.local/bin/ask-ai"
install -m 755 "$here/../delegate/handoff.sh" "$HOME/.local/bin/ai-handoff"
sed "s|:=\$HOME/work/shbvn}|:=$shb}|" "$here/ai-accounts.zsh" > "$HOME/.config/ai-accounts.zsh"

line='[ -f "$HOME/.config/ai-accounts.zsh" ] && source "$HOME/.config/ai-accounts.zsh"'
grep -qF 'ai-accounts.zsh' "$rc" 2>/dev/null || printf '\n# AI accounts (cld / cldx)\nexport PATH="$HOME/.local/bin:$PATH"\n%s\n' "$line" >> "$rc"

mem="$HOME/.claude-personal/CLAUDE.md"
grep -qF 'ask-ai gemini' "$mem" 2>/dev/null || { [ -s "$mem" ] && echo >> "$mem"; cat "$here/personal-CLAUDE.md" >> "$mem"; }

cat <<MSG
Xong. Repo công ty: $shb
Bước tiếp:
  1. Mở terminal mới.
  2. cd vào một repo SHBVN  → cld   → /login bằng tài khoản Claude Max của công ty.
  3. cd vào một repo cá nhân → cldx  → /login bằng tài khoản Claude Ultra cá nhân.
  4. Chạy 'agy' một lần để đăng nhập Google Ultra, rồi thử trong repo cá nhân:
       AI_DELEGATE=personal ask-ai gemini "Liệt kê các module chính của repo này"
  5. Trong cldx, gõ /memory để xác nhận quy tắc uỷ thác đã được nạp.
  6. Khi Claude Ultra chạm giới hạn: trong repo cá nhân gõ 'agyx' để làm tiếp bằng Google Ultra.
     (tuỳ chọn) chạy 'agy models', rồi thêm vào ~/.zshrc: export AGY_CLAUDE_MODEL="<tên model Claude Opus>"
  7. Để làm tiếp TỪ XA (điện thoại) khi Claude hết hạn mức:
       - chạy một lần trên Mac: agy remote-control start
       - dán nội dung setup/AGENTS-snippet.md vào AGENTS.md của từng repo cá nhân
       - trên điện thoại mở antigravity.google.com, chọn máy Mac, mở repo, gõ: "làm tiếp việc của Claude"
MSG
