#!/usr/bin/env bash
# Claude Code PreToolUse hook: chặn Driver ghi vào file của reviewer/owner. Exit 2 = chặn + báo lý do cho Claude.
f=$(python3 -c 'import sys,json;d=json.load(sys.stdin).get("tool_input",{});print(d.get("file_path") or d.get("notebook_path") or "")')
case "$f" in
  */docs/critique.md|*/docs/reviews/*|*/docs/acceptance/*|*/docs/STATUS.md)
    echo "BLOCKED: $f thuộc quyền ghi của reviewer/owner (AGENTS.md §2). Ghi phản hồi vào Implementation notes trong docs/plan.md hoặc ADR." >&2
    exit 2;;
esac
exit 0
