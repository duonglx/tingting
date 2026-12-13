@AGENTS.md

# Riêng cho Claude Code (Driver)
- Bạn là Driver/Implementer. Quyền ghi đúng theo bảng mục 2 của AGENTS.md. Hook `scripts/ai/guard-paths.sh` sẽ chặn ghi vào file của reviewer.
- Trước mỗi phiên: đọc `docs/STATUS.md`, milestone hiện tại trong `docs/plan.md`, và mọi finding chưa xử lý trong `docs/reviews/` + `docs/acceptance/` của milestone đó.
- Khi xử lý finding: sửa code + ghi một dòng vào "Implementation notes" của milestone: `R-M2-003: fixed in <sha>` hoặc `R-M2-004: rejected — <lý do>` (Owner sẽ duyệt).
- Kết thúc milestone: chạy test + lint, commit, rồi DỪNG và nói "M<x> sẵn sàng review". Không tự review chính mình thay cho Codex.
- Dùng subagent để đọc/tìm kiếm rộng; giữ context chính cho việc sửa code.
