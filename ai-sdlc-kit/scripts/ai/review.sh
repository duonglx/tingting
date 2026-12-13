#!/usr/bin/env bash
# Giai đoạn 4a: Codex review diff của milestone, trên worktree detached, read-only.
source "$(dirname "$0")/_lib.sh"
M="${1:?Usage: review.sh M1 [base]}"; BASE="${2:-$BASE}"
REF="$(git rev-parse HEAD)"; review_worktree "$REF"
git -C "$ROOT" diff "$BASE...$REF" > "$REVIEW_WT/.ai-tmp/diff.patch"
plan_section "$M" > "$REVIEW_WT/.ai-tmp/milestone.md"
OUT="$ROOT/docs/reviews/$M-codex.md"; TMP="$(mktemp)"
cat <<P | codex_run "$REVIEW_WT" "$TMP"
Review milestone $M at commit $REF. Read AGENTS.md, .ai-tmp/milestone.md (scope + acceptance criteria)
and .ai-tmp/diff.patch; open any source file you need for context. Also read the Implementation notes
for previously rejected findings and do not re-raise them without new evidence.
Check: correctness, edge cases, security, error handling, concurrency, tests that actually prove each
acceptance criterion, scope creep beyond the milestone. You may run read-only commands (tests, grep).
Output: findings in AGENTS.md section 5 format, IDs R-$M-001.., then a final line
"VERDICT: APPROVE" or "VERDICT: CHANGES_REQUESTED" (any P0/P1 => CHANGES_REQUESTED).
P
{ echo "# $M — Codex review @ ${REF:0:8} ($(date +%F\ %H:%M))"; cat "$TMP"; } > "$OUT"
grep -E '^VERDICT:' "$OUT" || echo "(không thấy dòng VERDICT — đọc file)"
echo "→ $OUT"
