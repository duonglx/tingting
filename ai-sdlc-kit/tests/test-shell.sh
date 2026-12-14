#!/usr/bin/env bash
# Test cài đặt + cld/cldx/agyx/claude trong zsh thật, với claude và agy giả lập. Chạy: tests/test-shell.sh
set -u
here=$(cd "$(dirname "$0")" && pwd); kit="$here/.."
command -v zsh >/dev/null || { echo "cần zsh"; exit 1; }
T=$(mktemp -d); H="$T/home"
mkdir -p "$H/work/shbvn/core" "$H/proj/app" "$H/proj/leak" "$T/bin"
printf '#!/bin/sh\necho "claude cfg=$CLAUDE_CONFIG_DIR delegate=${AI_DELEGATE:-off} args=$*"\n' > "$T/bin/claude"
printf '#!/bin/sh\n[ "$1" = usage ] && exit 0\nprintf "agy:"; for a in "$@"; do printf " [%%s]" "$(printf "%%s" "$a" | head -c 30 | tr "\\n" " ")"; done; echo\n' > "$T/bin/agy"
chmod +x "$T/bin/"*
for d in work/shbvn/core proj/app proj/leak; do (cd "$H/$d" && git init -q && git -c user.email=t@t -c user.name=t commit -q --allow-empty -m i); done
(cd "$H/proj/leak" && git remote add origin https://gitlab.shinhan.example/x.git)
ln -s "$H/work/shbvn" "$H/shortcut"
pass=0; fail=0
z() { ( cd "$1" && shift && HOME="$H" ZDOTDIR="$H" PATH="$T/bin:$PATH" zsh -ic "$*" 2>&1 | grep -v compinit ); }
expect() { # tên, chuỗi phải có trong output, thư mục, lệnh
  local name=$1 want=$2 dir=$3; shift 3; local out; out=$(z "$dir" "$@")
  case "$out" in *"$want"*) pass=$((pass+1)); echo "ok   $name";; *) fail=$((fail+1)); echo "FAIL $name: $out";; esac
}
inst() { HOME="$H" ZSHRC="$H/.zshrc" env "$@" bash "$kit/setup/install.sh" 2>&1; }

out=$(HOME="$H" ZSHRC="$H/.zshrc" env -u SHBVN_ROOT bash "$kit/setup/install.sh" 2>&1); case "$out" in *"phải đặt SHBVN_ROOT"*) pass=$((pass+1)); echo "ok   cài thiếu SHBVN_ROOT → từ chối";; *) fail=$((fail+1)); echo "FAIL cài thiếu SHBVN_ROOT: $out";; esac
out=$(inst SHBVN_ROOT="$H/khong-co"); case "$out" in *"không tồn tại"*) pass=$((pass+1)); echo "ok   cài với thư mục không tồn tại → từ chối";; *) fail=$((fail+1)); echo "FAIL: $out";; esac
inst SHBVN_ROOT="$H/work/shbvn/" SHBVN_REMOTE_PATTERN='gitlab\.shinhan' >/dev/null; inst SHBVN_ROOT="$H/work/shbvn/" SHBVN_REMOTE_PATTERN='gitlab\.shinhan' >/dev/null
n=$(grep -c 'source.*ai-accounts' "$H/.zshrc"); m=$(grep -c 'ask-ai gemini' "$H/.claude-personal/CLAUDE.md")
[ "$n" = 1 ] && [ "$m" -ge 1 ] && { pass=$((pass+1)); echo "ok   cài 2 lần không trùng (zshrc=$n)"; } || { fail=$((fail+1)); echo "FAIL cài 2 lần: zshrc=$n mem=$m"; }

expect "công ty: cld chạy đúng cấu hình"        "cfg=$H/.claude-shbvn delegate=off args=-p hi" "$H/work/shbvn/core" 'cld -p hi'
expect "công ty: cldx bị chặn"                  "cldx: đây là repo SHBVN"   "$H/work/shbvn/core" 'cldx'
expect "công ty: agyx bị chặn"                  "agyx: đây là repo SHBVN"   "$H/work/shbvn/core" 'agyx'
expect "công ty qua symlink: cldx bị chặn"      "cldx: đây là repo SHBVN"   "$H/shortcut/core"   'cldx'
expect "công ty qua symlink: cld chạy"          "cfg=$H/.claude-shbvn"      "$H/shortcut/core"   'cld'
expect "repo ngoài thư mục gốc nhưng remote công ty: cldx bị chặn" "cldx: đây là repo SHBVN" "$H/proj/leak" 'cldx'
expect "repo remote công ty: agyx bị chặn"      "agyx: đây là repo SHBVN"   "$H/proj/leak"       'agyx'
expect "repo remote công ty: ai-handoff bị chặn" "BLOCKED"                  "$H/proj/leak"       'ai-handoff'
expect "cá nhân: cldx chạy đúng cấu hình"       "cfg=$H/.claude-personal delegate=personal" "$H/proj/app" 'cldx'
expect "cá nhân: cld bị từ chối"                "cld: thư mục này không phải repo SHBVN" "$H/proj/app" 'cld'
expect "cá nhân: agyx truyền ngữ cảnh trong prompt" "agy: [-i] [# Handoff"   "$H/proj/app"        'agyx'
expect "cá nhân: agyx + model có dấu cách"      "agy: [--model] [Claude Opus 5.5 (Thinking)] [-i] [# Handoff" "$H/proj/app" 'AGY_CLAUDE_MODEL="Claude Opus 5.5 (Thinking)" agyx'
expect "cá nhân: agyx --fresh"                  "agy:"                      "$H/proj/app"        'agyx --fresh'
expect "claude trần bị nhắc"                    "Dùng 'cld'"                "$H/proj/app"        'claude'
expect "claude update vẫn chạy"                 "args=update"               "$H/proj/app"        'claude update'
expect "claude --version vẫn chạy"              "args=--version"            "$H/proj/app"        'claude --version'
expect "mất file cấu hình → cldx bị chặn"       "chưa xác định được"        "$H/proj/app"        'rm ~/.config/ai-accounts.conf; unset SHBVN_ROOT; cldx'
echo "passed=$pass failed=$fail"; [ $fail -eq 0 ]
