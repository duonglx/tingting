#!/usr/bin/env bash
# Cho clds và cldx dùng chung ngữ cảnh (lịch sử hội thoại), bộ nhớ và rule.
#
#   share-accounts.sh --dry-run   chỉ in ra sẽ làm gì, không đổi gì
#   share-accounts.sh             làm thật
#
# Cách làm: gộp các thư mục trong DIRS của hai thư mục cấu hình vào ~/.claude-shared
# rồi thay bằng symlink trỏ về đó, và thêm quyền ghi bộ nhớ vào settings.json của
# từng tài khoản. Đăng nhập, phần còn lại của settings.json, plugin, MCP vẫn riêng.
#
# An toàn:
#   - Không xoá gì: thư mục/file gốc được đổi tên thành <tên>.bak-<thời điểm>.
#   - Mỗi thư mục chỉ bị đổi tên SAU KHI đã đối chiếu từng file với bản gộp.
#   - Dừng nếu còn phiên Claude Code đang chạy hoặc không đủ dung lượng đĩa.
#   - Chạy lại nhiều lần không sao; hỏng giữa chừng thì chạy lại là tiếp tục.
set -euo pipefail

A="${CLDS_DIR:-$HOME/.claude-shbvn}"
B="${CLDX_DIR:-$HOME/.claude-personal}"
S="${CLAUDE_SHARED_DIR:-$HOME/.claude-shared}"
DIRS="projects file-history rules skills agents commands"
DRY=0
case "${1:-}" in
  --dry-run|-n) DRY=1 ;;
  "") ;;
  *) echo "Dùng: $0 [--dry-run]"; exit 2 ;;
esac
ts=$(date +%Y%m%d-%H%M%S)
conflicts=0
copied=0

say() { printf '%s\n' "$*"; }
die() { say "DỪNG: $*"; exit 1; }
label() { if [ "$1" = "$A" ]; then echo shbvn; else echo personal; fi; }

# ---------- kiểm tra trước ----------
[ -d "$A" ] || die "không thấy $A. Chạy setup/install.sh và đăng nhập clds trước."
[ -d "$B" ] || die "không thấy $B. Chạy setup/install.sh và đăng nhập cldx trước."
[ "$A" != "$B" ] || die "hai thư mục cấu hình trùng nhau."

running=""
for C in "$A" "$B"; do
  for j in "$C"/sessions/*.json; do
    [ -f "$j" ] || continue
    pid=$(basename "$j" .json)
    case "$pid" in ''|*[!0-9]*) continue ;; esac
    if kill -0 "$pid" 2>/dev/null; then running="$running $pid"; fi
  done
done
if command -v pgrep >/dev/null 2>&1; then
  for pid in $(pgrep -x claude 2>/dev/null || true); do running="$running $pid"; done
fi
if [ -n "$running" ]; then
  say "Có phiên Claude Code đang chạy (PID:$running)."
  if [ "$DRY" = 1 ]; then
    say "  (chạy thử nên vẫn tiếp tục; khi làm thật phải thoát hết)"
  elif [ "${FORCE:-0}" != 1 ]; then
    die "thoát hết các phiên rồi chạy lại. Nếu chắc chắn các PID trên không liên quan: FORCE=1."
  fi
fi

need=0
for d in $DIRS; do
  for C in "$B" "$A"; do
    if [ -d "$C/$d" ] && [ ! -L "$C/$d" ]; then
      k=$(du -sk "$C/$d" | awk '{print $1}')
      need=$((need + k))
    fi
  done
done
probe="$S"; [ -d "$probe" ] || probe=$(dirname "$S")
avail=$(df -Pk "$probe" | awk 'NR==2 {print $4}')
say "Cần chép khoảng $((need / 1024)) MB; đĩa còn $((avail / 1024)) MB."
[ $((need + need / 10)) -lt "$avail" ] || die "không đủ dung lượng đĩa."

# ---------- hàm ----------
# Đích mà bản sao của symlink $1 (nằm trong cây $2) sẽ trỏ tới.
# Link tuyệt đối: giữ nguyên. Link tương đối trỏ trong cùng cây: giữ nguyên.
# Link tương đối trỏ ra ngoài cây: đổi thành tuyệt đối để không gãy khi chuyển chỗ.
link_for() {
  local t d canon root
  t=$(readlink "$1")
  case "$t" in /*) printf '%s\n' "$t"; return 0 ;; esac
  d=$(cd "$(dirname "$1")" && pwd -P)
  if canon=$(cd "$d/$(dirname "$t")" 2>/dev/null && pwd -P); then
    root=$(cd "$2" && pwd -P)
    case "$canon/" in "$root"/*) printf '%s\n' "$t"; return 0 ;; esac
    printf '%s/%s\n' "$canon" "$(basename "$t")"
  else
    printf '%s/%s\n' "$d" "$t"
  fi
}

# same <file1> <root1> <file2> <root2>: hai mục có cùng nội dung không.
same() {
  if [ -L "$1" ] || [ -L "$3" ]; then
    [ -L "$1" ] && [ -L "$3" ] && [ "$(link_for "$1" "$2")" = "$(link_for "$3" "$4")" ]
  else
    cmp -s "$1" "$3"
  fi
}

# Chép một mục sang đích chưa tồn tại. File thường: chép ra tên tạm rồi đổi tên,
# để không bao giờ để lại file chép dở.
copy_one() {
  local src="$1" root="$2" dst="$3"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$src" ]; then
    ln -s "$(link_for "$src" "$root")" "$dst"
  else
    cp -p "$src" "$dst.tmp-share-$$"
    mv "$dst.tmp-share-$$" "$dst"
  fi
}

# merge <src> <dst> <nhãn> [<nguồn đã gộp trước, chỉ dùng khi chạy thử>]
merge() {
  local src="$1" dst="$2" lab="$3" prev="${4:-}" f other oroot
  while IFS= read -r f; do
    f=${f#./}
    other=""; oroot=""
    if [ -e "$dst/$f" ] || [ -L "$dst/$f" ]; then
      other="$dst/$f"; oroot="$dst"
    elif [ "$DRY" = 1 ] && [ -n "$prev" ] && { [ -e "$prev/$f" ] || [ -L "$prev/$f" ]; }; then
      other="$prev/$f"; oroot="$prev"
    fi
    if [ -n "$other" ]; then
      if ! same "$src/$f" "$src" "$other" "$oroot"; then
        conflicts=$((conflicts + 1))
        say "  TRÙNG: $f (bản của $lab sẽ nằm cạnh với đuôi .from-$lab)"
        if [ "$DRY" != 1 ] && ! { [ -e "$dst/$f.from-$lab" ] || [ -L "$dst/$f.from-$lab" ]; }; then
          copy_one "$src/$f" "$src" "$dst/$f.from-$lab"
        fi
      fi
    else
      copied=$((copied + 1))
      [ "$DRY" = 1 ] || copy_one "$src/$f" "$src" "$dst/$f"
    fi
  done < <(cd "$src" && find . \( -type f -o -type l \) -print)
}

# verify <src> <dst> <nhãn>: mọi mục của src phải có bản giống hệt trong dst.
verify() {
  local src="$1" dst="$2" lab="$3" f miss=0 n=0
  while IFS= read -r f; do
    f=${f#./}
    n=$((n + 1))
    if { [ -e "$dst/$f" ] || [ -L "$dst/$f" ]; } && same "$src/$f" "$src" "$dst/$f" "$dst"; then continue; fi
    if { [ -e "$dst/$f.from-$lab" ] || [ -L "$dst/$f.from-$lab" ]; } && same "$src/$f" "$src" "$dst/$f.from-$lab" "$dst"; then continue; fi
    miss=$((miss + 1))
    say "  THIẾU: $f"
  done < <(cd "$src" && find . \( -type f -o -type l \) -print)
  say "  Đối chiếu $n mục: thiếu $miss."
  [ "$miss" -eq 0 ]
}

# ---------- gộp thư mục ----------
if [ "$DRY" != 1 ]; then mkdir -p "$S"; chmod 700 "$S"; fi

for d in $DIRS; do
  [ "$DRY" = 1 ] || mkdir -p "$S/$d"
  prev=""
  for C in "$B" "$A"; do
    p="$C/$d"
    if [ -L "$p" ]; then
      [ "$(readlink "$p")" = "$S/$d" ] || say "BỎ QUA: $p đã là symlink trỏ nơi khác ($(readlink "$p"))"
      continue
    fi
    if [ -e "$p" ] && [ ! -d "$p" ]; then
      say "BỎ QUA: $p không phải thư mục"
      continue
    fi
    if [ -d "$p" ]; then
      say "Gộp $p"
      merge "$p" "$S/$d" "$(label "$C")" "$prev"
      prev="$p"
      [ "$DRY" = 1 ] && continue
      verify "$p" "$S/$d" "$(label "$C")" || die "bản gộp của $p chưa đủ. Chưa đổi gì ở thư mục này."
      mv "$p" "$p.bak-$ts"
    fi
    [ "$DRY" = 1 ] && continue
    if [ -e "$p" ] || [ -L "$p" ]; then die "$p vừa được tạo lại bởi chương trình khác."; fi
    ln -s "$S/$d" "$p"
  done
done

# ---------- CLAUDE.md mức người dùng ----------
# Mỗi thư mục cấu hình giữ một file một dòng, import file chung.
case "$S" in
  "$HOME"/*) rel=${S#"$HOME"/}; imp="@~/$rel/CLAUDE.md" ;;
  *) imp="@$S/CLAUDE.md" ;;
esac
for C in "$B" "$A"; do
  f="$C/CLAUDE.md"
  if [ -f "$f" ] && grep -qxF -e "$imp" "$f"; then continue; fi
  if [ "$DRY" = 1 ]; then
    if [ -s "$f" ]; then say "Sẽ chuyển nội dung $f vào $S/CLAUDE.md"; fi
    say "Sẽ ghi $f thành một dòng: $imp"
    continue
  fi
  if [ -s "$f" ]; then
    if [ ! -e "$S/CLAUDE.md" ]; then
      cp -p "$f" "$S/CLAUDE.md"
    elif ! cmp -s "$f" "$S/CLAUDE.md"; then
      { printf '\n<!-- chép từ %s -->\n' "$f"; cat "$f"; } >>"$S/CLAUDE.md"
    fi
  fi
  if [ -e "$f" ] || [ -L "$f" ]; then mv "$f" "$f.bak-$ts"; fi
  printf '%s\n' "$imp" >"$f"
done
if [ "$DRY" != 1 ] && [ ! -e "$S/CLAUDE.md" ]; then : >"$S/CLAUDE.md"; fi

# ---------- quyền ghi bộ nhớ ----------
# Khi projects/ là symlink, Claude Code không còn tự cho phép đọc/ghi file bộ nhớ
# (đã thử trên bản 2.1.347: nó hỏi quyền từng lần). Thêm quy tắc cho phép vào
# settings.json của từng tài khoản. Bản gốc của settings.json được giữ lại (.bak-*).
# shellcheck disable=SC2088  # dấu ~ ở đây là chữ, theo cú pháp quy tắc quyền của Claude Code
tilde() { case "$1" in "$HOME"/*) rel=${1#"$HOME"/}; printf '~/%s\n' "$rel" ;; *) printf '/%s\n' "$1" ;; esac; }
manual=0
for C in "$B" "$A"; do
  r1="Edit($(tilde "$C")/projects/**/memory/**)"
  r2="Edit($(tilde "$S")/projects/**/memory/**)"
  f="$C/settings.json"
  rc=0
  DRY="$DRY" python3 - "$f" "$ts" "$r1" "$r2" <<'PY' || rc=$?
import json, os, shutil, sys
path, ts, rules = sys.argv[1], sys.argv[2], sys.argv[3:]
path = os.path.realpath(path)
data = {}
if os.path.exists(path) and os.path.getsize(path) > 0:
    try:
        with open(path, encoding="utf-8") as fh:
            data = json.load(fh)
    except ValueError:
        sys.exit(3)
if not isinstance(data, dict):
    sys.exit(3)
perms = data.setdefault("permissions", {})
if not isinstance(perms, dict):
    sys.exit(3)
allow = perms.setdefault("allow", [])
if not isinstance(allow, list):
    sys.exit(3)
missing = [r for r in rules if r not in allow]
if not missing:
    sys.exit(0)
if os.environ.get("DRY") == "1":
    print("Sẽ thêm vào %s: %s" % (path, ", ".join(missing)))
    sys.exit(0)
if os.path.exists(path):
    shutil.copy2(path, path + ".bak-" + ts)
allow.extend(missing)
tmp = path + ".tmp-share-%d" % os.getpid()
with open(tmp, "w", encoding="utf-8") as fh:
    json.dump(data, fh, indent=2, ensure_ascii=False)
    fh.write("\n")
os.replace(tmp, path)
print("Đã thêm quyền ghi bộ nhớ vào %s" % path)
PY
  if [ "$rc" -ne 0 ]; then
    manual=1
    say "CẦN LÀM TAY: không sửa được $f (thiếu python3 hoặc file không phải JSON hợp lệ)."
    say "  Thêm hai dòng sau vào permissions.allow của file đó:"
    say "    \"$r1\""
    say "    \"$r2\""
  fi
done

# ---------- kết quả ----------
say ""
if [ "$DRY" = 1 ]; then
  say "CHẠY THỬ: chưa đổi gì. Sẽ chép $copied mục, $conflicts mục trùng tên khác nội dung."
  say "Làm thật: chạy lại không kèm --dry-run."
  exit 0
fi
say "Xong. Đã chép $copied mục. Dùng chung tại: $S"
say "  - Lịch sử hội thoại + bộ nhớ tự động: $S/projects"
say "  - Rule chung: $S/CLAUDE.md, $S/rules, $S/skills, $S/agents, $S/commands"
say "  - Bản gốc: các thư mục/file có đuôi .bak-$ts trong $A và $B"
if [ "$conflicts" -gt 0 ]; then
  say ""
  say "Có $conflicts mục trùng tên khác nội dung (các dòng TRÙNG ở trên)."
  say "Với file bộ nhớ: mở Claude trong dự án đó và bảo \"gộp các file .from-* trong thư mục memory vào file gốc\"."
fi
if [ "$manual" = 1 ]; then
  say ""
  say "Còn việc phải làm tay (dòng CẦN LÀM TAY ở trên). Chưa làm thì Claude sẽ hỏi quyền mỗi lần ghi bộ nhớ."
fi
