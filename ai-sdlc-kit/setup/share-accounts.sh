#!/usr/bin/env bash
# Cho clds và cldx dùng chung ngữ cảnh (lịch sử hội thoại), bộ nhớ và rule.
#
# Cách làm: gộp các thư mục dưới đây của hai thư mục cấu hình vào ~/.claude-shared
# rồi thay bằng symlink trỏ về đó. Đăng nhập, settings.json và plugin của mỗi
# tài khoản vẫn riêng.
#
# Không xoá gì: thư mục/file gốc được đổi tên thành <tên>.bak-<thời điểm>.
# Chạy lại nhiều lần không sao.
set -euo pipefail

A="${CLDS_DIR:-$HOME/.claude-shbvn}"
B="${CLDX_DIR:-$HOME/.claude-personal}"
S="${CLAUDE_SHARED_DIR:-$HOME/.claude-shared}"
DIRS="projects file-history rules skills agents commands"
ts=$(date +%Y%m%d-%H%M%S)
conflicts=0

say() { printf '%s\n' "$*"; }

if [ "${FORCE:-0}" != 1 ] && command -v pgrep >/dev/null 2>&1 && pgrep -x claude >/dev/null 2>&1; then
  say "Đang có phiên Claude Code chạy. Thoát hết các phiên rồi chạy lại (hoặc FORCE=1 để bỏ qua kiểm tra này)."
  exit 1
fi

label() { case "$1" in "$A") echo shbvn ;; *) echo personal ;; esac; }

# Chép file từ $1 sang $2, không ghi đè. File trùng tên khác nội dung được giữ
# cạnh bản đang có với đuôi .from-<nhãn>.
merge() {
  local src="$1" dst="$2" lab="$3" f list
  list=$(mktemp)
  ( cd "$src" && find . \( -type f -o -type l \) -print ) >"$list"
  while IFS= read -r f; do
    f=${f#./}
    if [ -e "$dst/$f" ] || [ -L "$dst/$f" ]; then
      if ! cmp -s "$src/$f" "$dst/$f"; then
        cp -pP "$src/$f" "$dst/$f.from-$lab"
        say "  TRÙNG: $dst/$f (bản của $lab lưu thành $f.from-$lab)"
        conflicts=$((conflicts + 1))
      fi
    else
      mkdir -p "$(dirname "$dst/$f")"
      cp -pP "$src/$f" "$dst/$f"
    fi
  done <"$list"
}

mkdir -p "$S" "$A" "$B"

for d in $DIRS; do
  mkdir -p "$S/$d"
  for C in "$B" "$A"; do
    p="$C/$d"
    if [ -L "$p" ]; then
      if [ "$(readlink "$p")" = "$S/$d" ]; then continue; fi
      say "BỎ QUA: $p đã là symlink trỏ nơi khác ($(readlink "$p"))"
      continue
    fi
    if [ -d "$p" ]; then
      say "Gộp $p"
      merge "$p" "$S/$d" "$(label "$C")"
      mv "$p" "$p.bak-$ts"
    fi
    ln -s "$S/$d" "$p"
  done
done

# CLAUDE.md mức người dùng: mỗi thư mục cấu hình giữ một file một dòng, import file chung.
case "$S" in
  "$HOME"/*) imp="@~/${S#"$HOME"/}/CLAUDE.md" ;;
  *) imp="@$S/CLAUDE.md" ;;
esac
for C in "$B" "$A"; do
  f="$C/CLAUDE.md"
  if [ -f "$f" ] && grep -qxF "$imp" "$f"; then continue; fi
  if [ -s "$f" ]; then
    if [ ! -e "$S/CLAUDE.md" ]; then
      cp -p "$f" "$S/CLAUDE.md"
    elif ! cmp -s "$f" "$S/CLAUDE.md"; then
      { printf '\n<!-- chép từ %s -->\n' "$f"; cat "$f"; } >>"$S/CLAUDE.md"
    fi
    mv "$f" "$f.bak-$ts"
  fi
  printf '%s\n' "$imp" >"$f"
done
[ -e "$S/CLAUDE.md" ] || : >"$S/CLAUDE.md"

say ""
say "Xong. Dùng chung tại: $S"
say "  - Lịch sử hội thoại + bộ nhớ tự động: $S/projects"
say "  - Rule chung: $S/CLAUDE.md, $S/rules, $S/skills, $S/agents, $S/commands"
say "  - Bản gốc: các thư mục/file có đuôi .bak-$ts trong $A và $B"
if [ "$conflicts" -gt 0 ]; then
  say ""
  say "Có $conflicts file trùng tên khác nội dung (xem các dòng TRÙNG ở trên)."
  say "Với file bộ nhớ, mở Claude trong dự án đó và bảo: \"gộp các file .from-* trong thư mục memory vào file gốc\"."
fi
