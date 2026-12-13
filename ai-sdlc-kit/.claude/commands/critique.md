---
description: Gọi Codex (và tùy chọn Gemini) phản biện docs/idea.md
argument-hint: [gemini]
---
Chạy bằng Bash: `WITH_GEMINI=$([ "$ARGUMENTS" = gemini ] && echo 1 || echo 0) scripts/ai/critique.sh` (timeout 15 phút).
Sau đó đọc round mới nhất trong `docs/critique.md`, in bảng tóm tắt ID | mức | tiêu đề. KHÔNG sửa critique.md, KHÔNG tự phản hồi — chờ tôi gõ /respond-critique.
