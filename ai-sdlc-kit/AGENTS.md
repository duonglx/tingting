# AGENTS.md — Hợp đồng chung cho mọi agent (Claude Code, Codex, Gemini/Antigravity)

> Nguồn sự thật DUY NHẤT về quy tắc. CLAUDE.md import file này. Không lặp lại quy tắc ở nơi khác.

## 1. Dự án
- Mục tiêu: <1–2 câu>. Stack: <ngôn ngữ, framework, DB>.
- Lệnh chuẩn (agent PHẢI dùng đúng các lệnh này):
  - Cài đặt: `<make setup>`
  - Test nhanh: `<make test>`  · Lint/format: `<make lint>`  · Build: `<make build>`
- Định nghĩa "xong" (DoD): test xanh + lint sạch + tiêu chí chấp nhận của milestone được tick + không có finding P0/P1 mở.

## 2. Vai trò & quyền ghi (WRITE OWNERSHIP) — bắt buộc
| Vai trò | Công cụ | Được GHI | Chỉ ĐỌC |
|---|---|---|---|
| Driver / Implementer | Claude Code | `src/**`, `tests/**`, cấu hình build, `docs/plan.md` (chỉ cột trạng thái + mục "Implementation notes"), `docs/decisions/*` | `docs/critique.md`, `docs/reviews/**`, `docs/acceptance/**` |
| Critic / Reviewer | Codex CLI | KHÔNG ghi trực tiếp. Output stdout → script ghi vào `docs/critique.md`, `docs/reviews/<M>-codex.md` | toàn bộ repo |
| Auditor / Acceptance | Gemini (Antigravity CLI / API) | KHÔNG ghi trực tiếp. Output → `docs/acceptance/<M>-gemini.md` | toàn bộ repo (bản đóng gói repomix) |
| Owner / Tech lead | Con người | Mọi thứ; là người DUY NHẤT đổi trạng thái gate trong `docs/STATUS.md` | — |

Quy tắc: một file chỉ có một chủ ghi. Reviewer luôn chạy sandbox read-only; việc ghi file review do script thực hiện, không do model.

## 3. Luồng trạng thái (đọc `docs/STATUS.md` trước khi làm bất cứ việc gì)
`IDEA → CRITIQUED → PLANNED → IMPLEMENTING(Mx) → REVIEWED(Mx) → ACCEPTED(Mx) → … → DONE`
- Không viết code khi STATUS chưa đạt `PLANNED`.
- Không bắt đầu Mx+1 khi Mx chưa `ACCEPTED` (trừ khi plan ghi rõ milestone độc lập → làm trong worktree riêng).

## 4. Artifacts bàn giao (handoff)
| File | Ai tạo | Nội dung |
|---|---|---|
| `docs/idea.md` | Owner + Claude/Gemini | Vấn đề, người dùng, phạm vi, ngoài phạm vi, ràng buộc, câu hỏi mở |
| `docs/critique.md` | Codex (qua script) | Finding có ID `C-###`, mức P0–P3, bằng chứng, đề xuất |
| `docs/decisions/ADR-###.md` | Claude (Owner duyệt) | Quyết định phản hồi từng finding: Accept / Reject (lý do) / Defer |
| `docs/plan.md` | Claude | Milestones nhỏ (≤ ~400 dòng diff mỗi M), tiêu chí chấp nhận kiểm chứng được |
| `docs/reviews/Mx-codex.md` | Codex (qua script) | Review diff của Mx, finding `R-Mx-###` |
| `docs/acceptance/Mx-gemini.md` | Gemini (qua script) | Đối chiếu plan ↔ code ↔ test; verdict PASS / PASS_WITH_NOTES / FAIL |
| `docs/STATUS.md` | Owner | Trạng thái hiện tại + milestone đang chạy |

## 5. Định dạng finding (mọi reviewer dùng chung)
```
### <ID> [P0|P1|P2|P3] <tiêu đề ngắn>
- Vị trí: path/to/file.ext:line (hoặc mục trong plan/idea)
- Vấn đề: <mô tả, kịch bản lỗi cụ thể: input → kết quả sai>
- Bằng chứng: <trích dẫn code/tài liệu>
- Đề xuất: <cách sửa tối thiểu>
```
P0 = sai dữ liệu / bảo mật / không chạy · P1 = bug thật trong luồng chính · P2 = edge case, bảo trì · P3 = nit.
Không có bằng chứng cụ thể → không được báo. Không bịa file/dòng.

## 6. Chuẩn code
- <style guide / formatter>. Hàm nhỏ, tên rõ, không thêm dependency khi chưa ghi vào ADR.
- Mọi bug fix kèm test tái hiện. Không tắt/skip test để cho xanh.
- Không commit secrets; config qua biến môi trường.
- Commit: Conventional Commits, mỗi milestone ≥ 1 commit, message có `Mx:` (vd `feat(M2): ...`).

## 7. Git
- Nhánh: `feat/<slug>-Mx`. Driver làm ở worktree chính; review chạy trên worktree detached `../<repo>-review` để không chạm cây đang sửa.
- Không rebase/force-push nhánh đang được review.
