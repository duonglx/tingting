---
description: Gọi Codex review diff của milestone
argument-hint: <M1|M2|...>
---
Chạy bằng Bash: `scripts/ai/review.sh $ARGUMENTS` (timeout 15 phút). Đọc `docs/reviews/$ARGUMENTS-codex.md`, in VERDICT và bảng ID | mức | tiêu đề. Không sửa code — chờ tôi gõ /address-review $ARGUMENTS.
