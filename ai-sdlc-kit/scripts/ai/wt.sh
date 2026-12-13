#!/usr/bin/env bash
# Tạo worktree riêng cho milestone độc lập để chạy một Claude Code thứ hai song song.
# Usage: wt.sh M3 [slug]   -> ../<repo>-M3 trên nhánh feat/<slug>-M3
source "$(dirname "$0")/_lib.sh"
M="${1:?M}"; SLUG="${2:-work}"; DIR="$ROOT/../$REPO-$M"
git worktree add -b "feat/$SLUG-$M" "$DIR" "$BASE"
echo "cd $DIR && claude   # rồi: /implement $M"
echo "Dọn: git worktree remove $DIR"
