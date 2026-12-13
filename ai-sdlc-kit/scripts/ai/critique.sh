#!/usr/bin/env bash
# Giai đoạn 2: ép phản biện idea/kiến trúc. Codex = critic chính; Gemini (tùy chọn) = góc nhìn thứ hai.
source "$(dirname "$0")/_lib.sh"
ROUND="$(date +%Y%m%d-%H%M)"; TMP="$(mktemp -d)"
PROMPT=$(cat <<P
You are an adversarial principal engineer. Read AGENTS.md, docs/idea.md and docs/decisions/*.
Goal: find the reasons this design will FAIL before any code exists: wrong assumptions, data-loss and
consistency risks, security/abuse, scalability cliffs, operational gaps, unclear scope, untestable requirements.
Rules: output ONLY findings in the exact format of AGENTS.md section 5, IDs C-${ROUND}-001.., sorted by severity.
At most 15 findings. No praise, no summary. If a finding is already answered by an ADR, skip it.
Finish with "## Questions for owner" (max 5).
P
)
echo "$PROMPT" | codex_run "$ROOT" "$TMP/codex.md"
{ echo; echo "## Round $ROUND — Codex"; cat "$TMP/codex.md"; } >> "$ROOT/docs/critique.md"

if [ "${WITH_GEMINI:-0}" = 1 ]; then
  gemini_run "$ROOT" "$TMP/gemini.md" "Read AGENTS.md, docs/idea.md, docs/critique.md (round $ROUND). Do NOT repeat existing findings. Add only missing ones (format AGENTS.md section 5, IDs C-$ROUND-G01..) focusing on requirement gaps and inconsistencies with any referenced external docs."
  { echo; echo "## Round $ROUND — Gemini"; cat "$TMP/gemini.md"; } >> "$ROOT/docs/critique.md"
fi
echo "→ docs/critique.md cập nhật (round $ROUND). Tiếp: trong Claude Code chạy /respond-critique"
