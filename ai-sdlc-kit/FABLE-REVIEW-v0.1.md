# Fable review — ai-sdlc-kit v0.1 (2026-12-13)

Reviewer: Fable (subagent độc lập, chỉ đọc). Phương pháp: chạy scripts với stub codex/agy/npx trên GNU bash 5.2; [ran] = đã tái hiện, [reasoned] = suy luận (chưa có CLI thật/macOS/bash 3.2).
Tổng: 3 P0 · 8 P1 · 9 P2 · 3 P3.

| ID | Mức | Vấn đề | Hướng sửa |
|---|---|---|---|
| F-001 | P0 [ran] | Model lỗi/rỗng/in "quota exhausted" → file review cũ hoặc rác vẫn được báo là kết quả, exit 0 | Ghi temp → validate non-empty + VERDICT ở cuối → mới move; exit code riêng; slash command STOP khi lỗi |
| F-002 | P0 | `agy` không có read-only thật; `critique.sh` chạy agy trong cây Driver | Không bao giờ chạy reviewer trong `$ROOT`; kiểm `git status --porcelain` sau mỗi lần; cân nhắc `sandbox-exec` |
| F-003 | P0 [ran] | `docs/reviews/`, `docs/acceptance/` rỗng không được track → clone mới ghi review thất bại sau khi đã tốn quota | `mkdir -p` + `.gitkeep` |
| F-004 | P1 [ran] | Diff rỗng / milestone không tồn tại vẫn gửi Codex, có thể APPROVE; path traversal qua tên milestone | Validate `^M[0-9]+$`, diff & section non-empty, cấm uncommitted |
| F-005 | P1 | Driver tự duyệt: sửa AC trong plan.md, ghi "rejected" khiến reviewer bỏ qua, ADR Reject | Tag `plan-approved` làm nguồn AC; `owner-ack` mới được bỏ qua finding |
| F-006 | P1 [ran] | File review không vào worktree nghiệm thu → Gemini không thấy finding Codex | Copy vào `.ai-tmp/`; script tự commit review |
| F-007 | P1 | Không ai ngoài Driver chạy test; "MET" dựa trên tên test | Script chạy `TEST_CMD`, đưa output cho reviewer; test đỏ thì dừng trước khi tốn quota |
| F-008 | P1 | Timeout 15–20 phút vượt giới hạn Bash tool mặc định; thiếu allow rule | `env` BASH_*_TIMEOUT_MS + `permissions.allow` trong settings.json |
| F-009 | P1 [ran] | Guard hook fail-open (đường dẫn tương đối, hoa/thường APFS, `..`, JSON lỗi, thiếu python3); không bảo vệ chính nó | jq, fail-closed, normalize + lowercase, bảo vệ `scripts/ai/*`, settings, AGENTS.md; pre-commit hook cho đường Bash |
| F-010 | P1 | Không có bước merge → diff cộng dồn, worktree song song từ base cũ | Bước merge sau ACCEPTED hoặc ghi base sha mỗi milestone |
| F-011 | P1 [ran] | Một worktree review dùng chung, không dọn → race, sai commit, file bẩn tồn đọng | Worktree tạm mỗi lần chạy + `trap` dọn |
| F-012 | P2 | Bắt VERDICT dễ vỡ (markdown) và bị prompt-injection | Parse dòng cuối; khai báo nội dung repo là untrusted; script tự tính verdict từ P0/P1 |
| F-013 | P2 | Vòng review ghi đè nhau; ID trùng nghĩa; respond-critique xử lý lại mọi vòng | Tên file/ID theo sha; chỉ xử lý round mới nhất |
| F-014 | P2 | repomix XML lớn đọc qua tool phân trang, path gitignored có thể bị từ chối; không pin version | Cho agy duyệt worktree trực tiếp hoặc pin + giới hạn kích thước |
| F-015 | P2 | 3 bộ từ vựng trạng thái chồng nhau; gate thủ công chặn chính lệnh resume | STATUS.md chỉ chứa quyết định Owner; tiến độ ở plan |
| F-016 | P2 | Song song sẽ conflict trên plan.md; `wt.sh` chạy lại lỗi | Mỗi milestone một file `docs/plan/Mx.md` |
| F-017 | P2 [ran] | `plan_section` nuốt mục không phải milestone, im lặng khi heading khác dạng | awk theo `$2==m` hoặc bỏ nhờ F-016 |
| F-018 | P2 | `unset` API key thiếu (CODEX_API_KEY, GEMINI_API_KEY…) và không áp cho pane Claude | Mở rộng unset; `env -u` trong layout; `doctor.sh` |
| F-019 | P2 | Chạy reviewer từ Bash của Claude chấp nhận được, nhưng Claude có thể đổi CODEX_CMD/BASE hoặc "sửa" script | Ghi provenance vào header; cấm set env; `/accept` mặc định chạy tay |
| F-020 | P2 | Không giới hạn kích thước diff (lockfile), prompt mời "độn" 15 finding | Exclude lockfile, trần ~200KB, "0 finding là hợp lệ", bắt trích dẫn |
| F-021 | P3 | Lỗi shell nhỏ: header mồ côi, mktemp không dọn, ROUND trùng phút, `cp -R` ghi đè | Xem chi tiết |
| F-022 | P3 | AC của E0–E5 khó kiểm; thiếu test lỗi (E3b), merge, macOS bash 3.2 | Thêm shellcheck + test stub trước E1 |
| F-023 | P3 | Claude gánh gần hết; Ultra dùng ít và đắt nhất (audit toàn repo mỗi milestone) | Đẩy việc đọc nhiều (scout, critique thứ 2) sang agy; audit toàn repo mỗi N milestone |

Giữ nguyên (Fable xác nhận đúng): D1 local, D2 một Driver + reviewer read-only, D3 AGENTS.md nguồn duy nhất, D4 script ghi chứ không phải model, D5 worktree snapshot, D6 gate thủ công, D8 lệnh qua biến môi trường, định dạng finding có bằng chứng.

Top 5 ưu tiên: (1) lỗi phải "kêu to" F-001/003/004; (2) cô lập agy + worktree tạm F-002/011; (3) đóng đường tự duyệt F-005/009; (4) test do script chạy + review tới được auditor F-007/006; (5) sửa hạ tầng luồng F-008/010/015.
