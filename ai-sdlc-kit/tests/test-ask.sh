#!/usr/bin/env bash
# Test ask.sh bằng CLI giả lập. Chạy: tests/test-ask.sh
set -u
here=$(cd "$(dirname "$0")" && pwd); ask="$here/../delegate/ask.sh"
export PATH="$here/stubs:$PATH"
export AI_DELEGATE=personal SHBVN_ROOT=/nonexistent-shbvn
t=$(mktemp -d)   # thư mục tạm, hệ điều hành tự dọn
cd "$t" && git init -q && echo a > f && git add f && git -c user.email=t@t -c user.name=t commit -qm i
pass=0; fail=0
check() { # tên, exit mong đợi, lệnh...
  local name=$1 want=$2; shift 2
  out=$("$@" 2>&1); got=$?
  if [ $got -eq "$want" ]; then pass=$((pass+1)); echo "ok   $name"; else fail=$((fail+1)); echo "FAIL $name (exit $got, muốn $want): $out"; fi
}
check "gemini trả lời"            0 "$ask" gemini "auth ở đâu?"
check "codex trả lời"             0 "$ask" codex "auth ở đâu?"
check "thiếu câu hỏi"             2 "$ask" gemini
check "provider lạ"               2 "$ask" foo "x"
check "gemini chưa đăng nhập"     5 env STUB_LOGIN_RC=1 "$ask" gemini "x"
check "gemini hết hạn mức"        3 env STUB_FAIL=1 "$ask" gemini "x"
check "gemini trả rỗng"           3 env STUB_EMPTY=1 "$ask" gemini "x"
check "gemini ghi lén file"       4 env STUB_WRITE=1 "$ask" gemini "x"
rm -f stub-wrote-this.txt
echo dirty >> f   # cây đang có thay đổi chưa commit vẫn phải chạy được
check "chạy khi cây đang bẩn"     0 "$ask" gemini "x"
check "cờ đặt sau -p bị bắt"      3 env AGY_FLAGS="--mode plan" AGY_BIN="$here/stubs/agy-badorder" "$ask" gemini "x"
check "không phải phiên cá nhân → chặn" 6 env -u AI_DELEGATE "$ask" gemini "x"
check "repo công ty → chặn"            6 env SHBVN_ROOT="$(dirname "$t")" "$ask" gemini "x"
check "repo công ty → chặn cả codex"   6 env SHBVN_ROOT="$(dirname "$t")" "$ask" codex "x"
echo "passed=$pass failed=$fail"; [ $fail -eq 0 ]
