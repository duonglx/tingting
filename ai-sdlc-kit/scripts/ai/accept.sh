#!/usr/bin/env bash
# Giai đoạn 4b: Gemini nghiệm thu tổng thể: plan ↔ code ↔ test ↔ review.
source "$(dirname "$0")/_lib.sh"
M="${1:?Usage: accept.sh M1}"
REF="$(git rev-parse HEAD)"; review_worktree "$REF"
# Đóng gói toàn repo cho cửa sổ ngữ cảnh lớn (tôn trọng .repomixignore).
( cd "$REVIEW_WT" && npx -y repomix --style xml -o .ai-tmp/repo-pack.xml >/dev/null )
OUT="$ROOT/docs/acceptance/$M-gemini.md"
gemini_run "$REVIEW_WT" "$OUT.tmp" "You are the acceptance auditor for milestone $M at commit $REF.
Read .ai-tmp/repo-pack.xml (whole repository), docs/idea.md, docs/plan.md, docs/decisions/*, docs/reviews/$M-codex.md.
Produce:
1) Table: each acceptance criterion of $M | evidence (file:line or test name) | MET / NOT MET / UNVERIFIABLE.
2) Drift: anything in code that contradicts idea.md, ADRs or plan scope (incl. later milestones started early).
3) Codex findings status: each R-$M-### -> resolved / still present / rejected-with-reason-ok.
4) New findings (AGENTS.md section 5 format, IDs A-$M-001..) only if not covered above.
Last line: VERDICT: PASS | PASS_WITH_NOTES | FAIL."
{ echo "# $M — Gemini acceptance @ ${REF:0:8} ($(date +%F\ %H:%M))"; cat "$OUT.tmp"; } > "$OUT"; rm -f "$OUT.tmp"
grep -E '^VERDICT:' "$OUT" || echo "(không thấy dòng VERDICT — đọc file)"
echo "→ $OUT. Owner cập nhật docs/STATUS.md nếu PASS."
