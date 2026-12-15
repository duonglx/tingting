#!/usr/bin/env bash
# Test setup/share-accounts.sh trên HOME giả. Chạy: tests/test-share.sh
set -u
here=$(cd "$(dirname "$0")" && pwd); kit="$here/.."
T=$(mktemp -d); H="$T/home"
A="$H/.claude-shbvn"; B="$H/.claude-personal"; S="$H/.claude-shared"
P="-Users-me-proj"
mkdir -p "$A/projects/$P/memory" "$B/projects/$P/memory" "$B/projects/-Users-me-other" "$B/skills/demo" "$A/rules"
echo '{"s":"a"}' > "$A/projects/$P/aaaa.jsonl"
echo '{"s":"b"}' > "$B/projects/$P/bbbb.jsonl"
echo '{"s":"o"}' > "$B/projects/-Users-me-other/cccc.jsonl"
echo "nho cua shbvn"    > "$A/projects/$P/memory/MEMORY.md"
echo "nho cua personal" > "$B/projects/$P/memory/MEMORY.md"
echo "giong nhau" > "$A/projects/$P/memory/same.md"; echo "giong nhau" > "$B/projects/$P/memory/same.md"
echo "skill" > "$B/skills/demo/SKILL.md"; echo "rule a" > "$A/rules/a.md"
echo "quy tac personal" > "$B/CLAUDE.md"; echo "quy tac shbvn" > "$A/CLAUDE.md"

pass=0; fail=0
ok() { if eval "$2"; then pass=$((pass+1)); echo "ok   $1"; else fail=$((fail+1)); echo "FAIL $1"; fi; }
run() { HOME="$H" FORCE=1 bash "$kit/setup/share-accounts.sh"; }

out1=$(run 2>&1); rc1=$?
ok "chạy lần 1 thành công"                 '[ $rc1 -eq 0 ]'
ok "projects của hai bên là symlink chung" '[ "$(readlink "$A/projects")" = "$S/projects" ] && [ "$(readlink "$B/projects")" = "$S/projects" ]'
ok "hội thoại hai tài khoản nằm chung"     '[ -f "$S/projects/$P/aaaa.jsonl" ] && [ -f "$S/projects/$P/bbbb.jsonl" ] && [ -f "$S/projects/-Users-me-other/cccc.jsonl" ]'
ok "tài khoản kia nhìn thấy hội thoại"     '[ -f "$A/projects/$P/bbbb.jsonl" ] && [ -f "$B/projects/$P/aaaa.jsonl" ]'
ok "bộ nhớ trùng: giữ cả hai bản"          '[ "$(cat "$S/projects/$P/memory/MEMORY.md")" = "nho cua personal" ] && [ "$(cat "$S/projects/$P/memory/MEMORY.md.from-shbvn")" = "nho cua shbvn" ]'
ok "file giống nhau không tạo bản trùng"   '[ ! -e "$S/projects/$P/memory/same.md.from-shbvn" ]'
ok "báo có file trùng"                     'printf "%s" "$out1" | grep -q "TRÙNG"'
ok "skills, rules dùng chung"              '[ -f "$A/skills/demo/SKILL.md" ] && [ -f "$B/rules/a.md" ]'
ok "CLAUDE.md chung gồm rule hai bên"      'grep -q "quy tac personal" "$S/CLAUDE.md" && grep -q "quy tac shbvn" "$S/CLAUDE.md"'
ok "CLAUDE.md mỗi bên chỉ còn dòng import" '[ "$(cat "$A/CLAUDE.md")" = "@~/.claude-shared/CLAUDE.md" ] && [ "$(cat "$B/CLAUDE.md")" = "@~/.claude-shared/CLAUDE.md" ]'
ok "bản gốc còn nguyên (.bak-*)"           'ls -d "$A"/projects.bak-* "$B"/projects.bak-* "$A"/CLAUDE.md.bak-* "$B"/CLAUDE.md.bak-* >/dev/null 2>&1 && [ "$(cat "$A"/projects.bak-*/"$P"/memory/MEMORY.md)" = "nho cua shbvn" ]'

before=$(cd "$S" && find . -type f | sort | xargs cksum)
sleep 1; out2=$(run 2>&1); rc2=$?
after=$(cd "$S" && find . -type f | sort | xargs cksum)
ok "chạy lần 2 không đổi gì"               '[ $rc2 -eq 0 ] && [ "$before" = "$after" ] && [ "$(ls -d "$A"/projects.bak-* | wc -l)" -eq 1 ]'

echo "moi" > "$A/projects/$P/dddd.jsonl"
ok "ghi qua một bên, bên kia thấy ngay"    '[ -f "$B/projects/$P/dddd.jsonl" ]'

echo "passed=$pass failed=$fail"; [ $fail -eq 0 ]
