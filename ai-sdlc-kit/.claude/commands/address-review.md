---
description: Xử lý finding từ Codex/Gemini cho một milestone
argument-hint: <M1|M2|...>
---
Đọc `docs/reviews/$ARGUMENTS-codex.md` và `docs/acceptance/$ARGUMENTS-gemini.md` (nếu có).
Với mỗi finding: kiểm chứng lại trên code thật trước. Nếu đúng → sửa + thêm test tái hiện. Nếu sai → không sửa, ghi lý do.
Ghi kết quả từng ID vào "Implementation notes" của $ARGUMENTS. Chạy lại test + lint, commit `fix($ARGUMENTS): address review`, đổi status → IN_REVIEW, rồi DỪNG.
