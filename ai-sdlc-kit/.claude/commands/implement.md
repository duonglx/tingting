---
description: Triển khai một milestone
argument-hint: <M1|M2|...>
---
Triển khai milestone $ARGUMENTS trong `docs/plan.md`.
1. Kiểm `docs/STATUS.md`: state phải là PLANNED/ACCEPTED (milestone trước) — nếu không, dừng và báo.
2. Đổi status milestone → IN_PROGRESS. Tạo/checkout nhánh `feat/<slug>-$ARGUMENTS` nếu chưa có.
3. Viết test cho từng tiêu chí chấp nhận trước, rồi code cho đến khi xanh. Giữ phạm vi đúng milestone.
4. Chạy test + lint theo AGENTS.md. Commit `feat($ARGUMENTS): ...`.
5. Đổi status → IN_REVIEW, ghi tóm tắt vào "Implementation notes", rồi DỪNG.
