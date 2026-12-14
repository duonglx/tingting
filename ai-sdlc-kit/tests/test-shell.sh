#!/usr/bin/env bash
# Test cài đặt + clds/cldx/agyx trong zsh thật, với claude và agy giả lập. Chạy: tests/test-shell.sh
set -u
here=$(cd "$(dirname "$0")" && pwd); kit="$here/.."
command -v zsh >/dev/null || { echo "cần zsh"; exit 1; }
T=$(mktemp -d); H="$T/home"; mkdir -p "$H/proj/app" "$T/bin"
printf '#!/bin/sh\necho "claude cfg=$CLAUDE_CONFIG_DIR args=$*"\n' > "$T/bin/claude"
printf '#!/bin/sh\n[ "$1" = usage ] && exit 0\nprintf "agy:"; for a in "$@"; do printf " [%%s]" "$(printf "%%s" "$a" | head -c 30 | tr "\\n" " ")"; done; echo\n' > "$T/bin/agy"
chmod +x "$T/bin/"*
(cd "$H/proj/app" && git init -q && git -c user.email=t@t -c user.name=t commit -q --allow-empty -m i)
pass=0; fail=0
z() { ( cd "$H/proj/app" && HOME="$H" ZDOTDIR="$H" PATH="$T/bin:$PATH" zsh -ic "$*" 2>&1 | grep -v compinit ); }
expect() { local name=$1 want=$2; shift 2; local out; out=$(z "$@")
  case "$out" in *"$want"*) pass=$((pass+1)); echo "ok   $name";; *) fail=$((fail+1)); echo "FAIL $name: $out";; esac; }
HOME="$H" ZSHRC="$H/.zshrc" bash "$kit/setup/install.sh" >/dev/null; HOME="$H" ZSHRC="$H/.zshrc" bash "$kit/setup/install.sh" >/dev/null
n=$(grep -c 'source.*ai-accounts' "$H/.zshrc"); m=$(grep -c 'ask-ai gemini' "$H/.claude-personal/CLAUDE.md")
[ "$n" = 1 ] && [ "$m" -ge 1 ] && { pass=$((pass+1)); echo "ok   cài 2 lần không trùng"; } || { fail=$((fail+1)); echo "FAIL cài 2 lần: zshrc=$n mem=$m"; }
expect "clds dùng cấu hình công ty"        "cfg=$H/.claude-shbvn args=-p hi"   'clds -p hi'
expect "cldx dùng cấu hình cá nhân"        "cfg=$H/.claude-personal args="     'cldx'
expect "claude trần vẫn chạy bình thường"  "cfg= args=update"                  'claude update'
expect "agyx truyền ngữ cảnh trong prompt" "agy: [-i] [# Handoff"              'agyx'
expect "agyx + model có dấu cách"          "agy: [--model] [Claude Opus 5.5 (Thinking)] [-i] [# Handoff" 'AGY_CLAUDE_MODEL="Claude Opus 5.5 (Thinking)" agyx'
expect "agyx --fresh"                      "agy:"                              'agyx --fresh'
expect "ask-ai gọi được từ shell"          "stub answer"                       "PATH=$here/stubs:\$PATH ask-ai gemini 'x'"
echo "passed=$pass failed=$fail"; [ $fail -eq 0 ]
