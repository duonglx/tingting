#!/usr/bin/env bash
# Test setup/share-accounts.sh trên HOME giả. Chạy: tests/test-share.sh
# Thử bằng bash khác (ví dụ bash 3.2 như macOS): BASH_BIN=/đường/dẫn/bash tests/test-share.sh
set -u
here=$(cd "$(dirname "$0")" && pwd); kit="$here/.."
BASH_BIN="${BASH_BIN:-bash}"
T=$(mktemp -d)
P="-Users-me-proj"
pass=0; fail=0
ok() { if eval "$2"; then pass=$((pass+1)); echo "ok   $1"; else fail=$((fail+1)); echo "FAIL $1"; fi; }

# Tạo một HOME giả mới trong $T/$1 và đặt H, A, B, S.
mkhome() {
  H="$T/$1/home"; A="$H/.claude-shbvn"; B="$H/.claude-personal"; S="$H/.claude-shared"
  mkdir -p "$A/projects/$P/memory" "$B/projects/$P/memory" "$B/projects/-Users-me-other" "$B/skills/demo" "$A/rules"
  echo '{"s":"a"}' > "$A/projects/$P/aaaa.jsonl"
  echo '{"s":"b"}' > "$B/projects/$P/bbbb.jsonl"
  echo '{"s":"o"}' > "$B/projects/-Users-me-other/cccc.jsonl"
  echo "nho cua shbvn"    > "$A/projects/$P/memory/MEMORY.md"
  echo "nho cua personal" > "$B/projects/$P/memory/MEMORY.md"
  echo "giong nhau" > "$A/projects/$P/memory/same.md"; echo "giong nhau" > "$B/projects/$P/memory/same.md"
  echo "co dau cach" > "$A/projects/$P/ten co dau cach.jsonl"
  echo "skill" > "$B/skills/demo/SKILL.md"; echo "rule a" > "$A/rules/a.md"
  echo "quy tac personal" > "$B/CLAUDE.md"; echo "quy tac shbvn" > "$A/CLAUDE.md"
  printf '{ "model": "opus", "permissions": { "allow": ["Bash(ask-ai:*)"], "deny": ["Read(./.env)"] } }\n' > "$B/settings.json"
}
run() { HOME="$H" FORCE=1 "$BASH_BIN" "$kit/setup/share-accounts.sh" "$@"; }
snap() { (cd "$H" && find . \( -type f -o -type l \) | sort | while IFS= read -r f; do if [ -L "$f" ]; then echo "L $f $(readlink "$f")"; else echo "F $f $(cksum < "$f")"; fi; done); }

echo "# bash: $("$BASH_BIN" --version | head -1)"

# ---- 1. chạy thử không đổi gì ----
mkhome dry
before=$(snap); outd=$(run --dry-run 2>&1); rcd=$?; after=$(snap)
ok "chạy thử: thành công, không đổi gì"     '[ $rcd -eq 0 ] && [ "$before" = "$after" ] && [ ! -e "$S" ]'
ok "chạy thử: báo đúng file trùng"          'printf "%s" "$outd" | grep -q "TRÙNG: $P/memory/MEMORY.md" && printf "%s" "$outd" | grep -q "1 mục trùng"'
ok "chạy thử: không báo trùng file giống nhau" '! printf "%s" "$outd" | grep -q "same.md"'

# ---- 2. làm thật ----
mkhome real
out1=$(run 2>&1); rc1=$?
ok "chạy lần 1 thành công"                  '[ $rc1 -eq 0 ]'
ok "projects của hai bên là symlink chung"  '[ "$(readlink "$A/projects")" = "$S/projects" ] && [ "$(readlink "$B/projects")" = "$S/projects" ]'
ok "hội thoại hai tài khoản nằm chung"      '[ -f "$S/projects/$P/aaaa.jsonl" ] && [ -f "$S/projects/$P/bbbb.jsonl" ] && [ -f "$S/projects/-Users-me-other/cccc.jsonl" ]'
ok "tài khoản kia nhìn thấy hội thoại"      '[ -f "$A/projects/$P/bbbb.jsonl" ] && [ -f "$B/projects/$P/aaaa.jsonl" ]'
ok "tên file có dấu cách"                   '[ "$(cat "$B/projects/$P/ten co dau cach.jsonl")" = "co dau cach" ]'
ok "bộ nhớ trùng: giữ cả hai bản"           '[ "$(cat "$S/projects/$P/memory/MEMORY.md")" = "nho cua personal" ] && [ "$(cat "$S/projects/$P/memory/MEMORY.md.from-shbvn")" = "nho cua shbvn" ]'
ok "file giống nhau không tạo bản trùng"    '[ ! -e "$S/projects/$P/memory/same.md.from-shbvn" ]'
ok "báo có file trùng + đối chiếu đủ"       'printf "%s" "$out1" | grep -q "TRÙNG" && ! printf "%s" "$out1" | grep -q "THIẾU"'
ok "skills, rules dùng chung"               '[ -f "$A/skills/demo/SKILL.md" ] && [ -f "$B/rules/a.md" ]'
ok "CLAUDE.md chung gồm rule hai bên"       'grep -q "quy tac personal" "$S/CLAUDE.md" && grep -q "quy tac shbvn" "$S/CLAUDE.md"'
ok "CLAUDE.md mỗi bên chỉ còn dòng import"  '[ "$(cat "$A/CLAUDE.md")" = "@~/.claude-shared/CLAUDE.md" ] && [ "$(cat "$B/CLAUDE.md")" = "@~/.claude-shared/CLAUDE.md" ]'
ok "bản gốc còn nguyên (.bak-*)"            'ls -d "$A"/projects.bak-* "$B"/projects.bak-* "$A"/CLAUDE.md.bak-* "$B"/CLAUDE.md.bak-* >/dev/null 2>&1 && [ "$(cat "$A"/projects.bak-*/"$P"/memory/MEMORY.md)" = "nho cua shbvn" ] && [ "$(cat "$A"/CLAUDE.md.bak-*)" = "quy tac shbvn" ]'
ok "thư mục chung chỉ chủ đọc được"         '[ "$(ls -ld "$S" | cut -c1-10)" = "drwx------" ]'
ok "settings.json: có quyền ghi bộ nhớ"     'grep -qF "Edit(~/.claude-shbvn/projects/**/memory/**)" "$A/settings.json" && grep -qF "Edit(~/.claude-shared/projects/**/memory/**)" "$A/settings.json" && grep -qF "Edit(~/.claude-personal/projects/**/memory/**)" "$B/settings.json"'
ok "settings.json: giữ nguyên phần có sẵn"  'python3 -c "import json,sys; d=json.load(open(sys.argv[1])); a=d[\"permissions\"][\"allow\"]; sys.exit(0 if d[\"model\"]==\"opus\" and \"Bash(ask-ai:*)\" in a and len(a)==3 and d[\"permissions\"][\"deny\"]==[\"Read(./.env)\"] else 1)" "$B/settings.json" && ls "$B"/settings.json.bak-* >/dev/null 2>&1'
ok "không còn file tạm"                     '[ -z "$(find "$S" -name "*.tmp-share-*")" ]'
before=$(snap); sleep 1; out2=$(run 2>&1); rc2=$?; after=$(snap)
ok "chạy lần 2 không đổi gì"                '[ $rc2 -eq 0 ] && [ "$before" = "$after" ]'
echo "moi" > "$A/projects/$P/dddd.jsonl"
ok "ghi qua một bên, bên kia thấy ngay"     '[ -f "$B/projects/$P/dddd.jsonl" ]'

# ---- 3. symlink bên trong thư mục ----
mkhome links
mkdir -p "$H/dotfiles/skill-x" "$H/dotfiles/skill-y"; echo x > "$H/dotfiles/skill-x/SKILL.md"; echo y > "$H/dotfiles/skill-y/SKILL.md"
ln -s "$H/dotfiles/skill-x" "$B/skills/abs"            # tuyệt đối, trỏ tới thư mục
ln -s ../../dotfiles/skill-y "$B/skills/rel-out"       # tương đối, trỏ ra ngoài cây
ln -s demo "$B/skills/rel-in"                          # tương đối, trỏ trong cây
ln -s /khong/ton/tai "$B/skills/dangling"              # link gãy
mkdir -p "$A/skills"; ln -s "$H/dotfiles/skill-x" "$A/skills/abs"   # cùng đích: không phải trùng
ln -s "$H/dotfiles/skill-y" "$A/skills/rel-in"                      # khác đích: trùng
out3=$(run 2>&1); rc3=$?
ok "symlink: chạy thành công"               '[ $rc3 -eq 0 ]'
ok "symlink tuyệt đối tới thư mục dùng được" '[ "$(cat "$A/skills/abs/SKILL.md")" = x ]'
ok "symlink tương đối ra ngoài không gãy"   '[ "$(cat "$A/skills/rel-out/SKILL.md")" = y ]'
ok "symlink tương đối trong cây giữ nguyên" '[ "$(readlink "$S/skills/rel-in")" = demo ] && [ "$(cat "$A/skills/rel-in/SKILL.md")" = skill ]'
ok "symlink gãy được chép y nguyên"         '[ "$(readlink "$S/skills/dangling")" = /khong/ton/tai ]'
ok "symlink cùng đích không tính là trùng"  '[ ! -L "$S/skills/abs.from-shbvn" ]'
ok "symlink khác đích: giữ cả hai"          '[ "$(readlink "$S/skills/rel-in.from-shbvn")" = "$H/dotfiles/skill-y" ]'

# ---- 4. các trường hợp phải dừng ----
mkhome nodir; mv "$A" "$A.gone"
outn=$(run 2>&1); rcn=$?
ok "thiếu thư mục cấu hình: dừng, không tạo gì" '[ $rcn -ne 0 ] && [ ! -e "$S" ] && [ ! -e "$A" ] && [ ! -L "$B/projects" ]'

mkhome running; mkdir -p "$B/sessions"; sleep 60 & spid=$!; echo '{}' > "$B/sessions/$spid.json"
before=$(snap); outr=$(HOME="$H" "$BASH_BIN" "$kit/setup/share-accounts.sh" 2>&1); rcr=$?; after=$(snap)
kill "$spid" 2>/dev/null
ok "còn phiên đang chạy: dừng, không đổi gì" '[ $rcr -ne 0 ] && [ "$before" = "$after" ] && printf "%s" "$outr" | grep -q "$spid"'

mkhome badarg
outb=$(run --xyz 2>&1); rcb=$?
ok "tham số lạ: dừng"                        '[ $rcb -eq 2 ] && [ ! -e "$S" ]'

# ---- 5. hỏng giữa chừng rồi chạy lại ----
mkhome resume
mkdir -p "$S/projects/$P"; echo "chep do" > "$S/projects/$P/bbbb.jsonl.tmp-share-999"   # file tạm của lần chạy bị ngắt
cp -p "$B/projects/$P/bbbb.jsonl" "$S/projects/$P/bbbb.jsonl"                             # đã chép xong 1 file
out5=$(run 2>&1); rc5=$?
ok "chạy lại sau khi bị ngắt"                '[ $rc5 -eq 0 ] && [ -f "$A/projects/$P/bbbb.jsonl" ] && [ ! -e "$S/projects/$P/bbbb.jsonl.from-personal" ] && ! printf "%s" "$out5" | grep -q "THIẾU"'

mkhome foreign; mkdir -p "$H/elsewhere"; rmdir "$A/rules" 2>/dev/null; rm -f "$A/rules/a.md"; rmdir "$A/rules" 2>/dev/null; ln -s "$H/elsewhere" "$A/rules"
out6=$(run 2>&1); rc6=$?
ok "symlink có sẵn trỏ nơi khác: để nguyên"  '[ $rc6 -eq 0 ] && [ "$(readlink "$A/rules")" = "$H/elsewhere" ] && printf "%s" "$out6" | grep -q "BỎ QUA"'

mkhome badjson; echo '{ hong json' > "$A/settings.json"
out7=$(run 2>&1); rc7=$?
ok "settings.json hỏng: không đụng, báo làm tay" '[ $rc7 -eq 0 ] && [ "$(cat "$A/settings.json")" = "{ hong json" ] && printf "%s" "$out7" | grep -q "CẦN LÀM TAY" && [ -L "$A/projects" ]'

echo "passed=$pass failed=$fail"; [ $fail -eq 0 ]
