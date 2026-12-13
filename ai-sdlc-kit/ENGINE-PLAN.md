# ENGINE-PLAN — Quy trình phát triển đa agent (Claude Code · Codex · Gemini/Antigravity)

> Tài liệu để **review độc lập** (Fable). Trạng thái: DRAFT v0.1 · 2026-12-13 · Tác giả: Claude Code (phiên cloud) theo yêu cầu Owner.
> Bộ khung kèm theo nằm cùng thư mục (`AGENTS.md`, `CLAUDE.md`, `docs/`, `.claude/`, `scripts/ai/`). Chưa chạy end-to-end với CLI thật.

## 1. Bối cảnh & mục tiêu
- Owner là solo dev / tech lead trên macOS, có 3 gói đăng ký: Claude (Claude Code CLI), ChatGPT (Codex CLI), Google AI Ultra (Antigravity CLI `agy`).
- Mục tiêu: quy trình khép kín 4 giai đoạn trên **một repo**: (1) Ideation & Spec → (2) Adversarial Critique → (3) Implementation → (4) Cross-Review & Acceptance.
- Mục tiêu phụ quan trọng: **dàn tải token qua 3 gói đăng ký** (dùng hạn mức gói, không dùng API trả theo lượt), tránh vendor lock-in, mọi tri thức lưu bằng Markdown trong repo.

## 2. Phạm vi
- In: hợp đồng vai trò (AGENTS.md), artifacts bàn giao, slash commands Claude Code, scripts gọi Codex/agy headless, hook chặn ghi sai quyền, worktree cho review & song song, layout terminal.
- Out: CI/CD cloud, dashboard, chạy >2 agent code song song, tự động merge, dùng API key trả phí làm đường chính.

## 3. Quyết định kiến trúc (cần review)
| ID | Quyết định | Lý do | Phương án đã loại |
|---|---|---|---|
| D1 | **Chạy local trên Mac của Owner**, không chạy trên cloud | Đăng nhập gói (Claude, ChatGPT, Google Ultra) nằm trên máy Owner; `agy` cần tài khoản cá nhân; repo + IDE ở đó | Cloud session: không có `codex`/`agy`, phải dùng API key → mất lợi thế hạn mức gói |
| D2 | **Claude Code CLI = bộ điều khiển chính (Driver)**; Codex & agy là **tiến trình con read-only** gọi qua `scripts/ai/*.sh` (từ slash command `/critique`, `/review`, `/accept` hoặc gõ tay ở pane khác) | Một điểm điều khiển, Claude giỏi thao tác đa file + chạy lệnh; reviewer độc lập về model nên phản biện không "tự khen mình" | Plugin điều phối (maestro, rjmurillo/ai-agents, Agent Orchestrator): thêm lớp bảo trì, state định dạng riêng, lock-in; overkill cho solo |
| D3 | **AGENTS.md là nguồn quy tắc duy nhất**; CLAUDE.md = `@AGENTS.md` + phần riêng; GEMINI.md symlink nếu cần | Codex đọc AGENTS.md gốc; tránh lệch quy tắc giữa các file | Mỗi tool một file quy tắc riêng → drift |
| D4 | **Mỗi file một chủ ghi**; reviewer không ghi trực tiếp — script ghi stdout của model vào `docs/reviews|acceptance|critique` | Loại bỏ xung đột ghi đè; reviewer chạy sandbox read-only | Cho reviewer sửa code trực tiếp → xung đột, khó quy trách nhiệm |
| D5 | Review chạy trên **worktree detached** `../<repo>-review` tại commit cần review | Driver tiếp tục sửa mà không làm lệch nội dung đang review | Review trên cây đang sửa |
| D6 | **Gate thủ công** bằng `docs/STATUS.md` (chỉ Owner sửa) | Con người giữ quyết định chuyển pha; rẻ, rõ ràng | Tự động hoá chuyển pha theo VERDICT |
| D7 | Codex chỉ nhận **diff + đoạn milestone**; Gemini nhận **toàn repo đóng gói bằng repomix** | Tiết kiệm token Codex; khai thác cửa sổ ngữ cảnh lớn của Gemini | Gửi toàn repo cho mọi reviewer |
| D8 | Lệnh model cấu hình qua biến `CODEX_CMD`, `GEMINI_CMD`; mặc định `codex exec --sandbox read-only` và `agy -p` | Đổi CLI/model không phải sửa quy trình; chống lock-in | Hard-code |
| D9 | **Không dùng API key làm đường chính**; `unset ANTHROPIC_API_KEY OPENAI_API_KEY` khi chạy; Gemini API key chỉ là dự phòng tràn có budget cap | Biến môi trường API key có thể khiến CLI chuyển sang tính tiền API | — |

## 4. Kiến trúc tổng quan
```
Owner ──(gate: docs/STATUS.md)──────────────────────────────────────────┐
  │                                                                     │
  ▼                                                                     │
Claude Code CLI (Driver, worktree chính, ghi src/tests/plan/ADR)        │
  │  /spec  /respond-critique  /plan  /implement Mx  /address-review Mx │
  │  /critique ─► scripts/ai/critique.sh ─► codex exec (read-only) ─► docs/critique.md
  │  /review Mx ─► scripts/ai/review.sh ─► worktree ../repo-review ─► codex ─► docs/reviews/Mx-codex.md
  │  /accept Mx ─► scripts/ai/accept.sh ─► repomix ─► agy (Ultra) ─► docs/acceptance/Mx-gemini.md
  └─ hook PreToolUse guard-paths.sh: chặn Driver ghi critique/reviews/acceptance/STATUS
```
Luồng trạng thái: `IDEA → CRITIQUED → PLANNED → IMPLEMENTING(Mx) → REVIEWED(Mx) → ACCEPTED(Mx) → … → DONE`.

## 5. Kế hoạch triển khai engine (trên Mac của Owner)
### E0 — Chuẩn bị môi trường
- Cài/kiểm: `claude`, `codex` (đăng nhập ChatGPT), `agy` (đăng nhập Google Ultra), `git ≥ 2.30`, `node ≥ 20` (repomix), `python3`, `jq`, `zellij`, `lazygit`, `git-delta`.
- AC: `claude --version`, `codex login status` (hoặc tương đương), `agy --help` chạy được; `env | grep -E 'ANTHROPIC_API_KEY|OPENAI_API_KEY'` rỗng.
### E1 — Xác minh giao diện headless của 2 CLI (rủi ro lớn nhất)
- Xác nhận cờ thật: `codex exec` có `--sandbox read-only`, `-C <dir>`, `-o <file>`, đọc prompt từ stdin `-`; `agy` có chế độ in kết quả không tương tác (`-p`?) và chế độ chỉ đọc.
- Sửa `scripts/ai/_lib.sh` cho khớp.
- AC: một prompt "liệt kê 3 file lớn nhất repo" chạy qua `codex_run` và `gemini_run`, trả về file output, **không có file nào trong repo bị thay đổi** (`git status` sạch).
### E2 — Repo sandbox thử nghiệm
- Tạo repo nhỏ (ví dụ CLI todo), copy kit, điền mục 1 AGENTS.md (lệnh test/lint thật).
- AC: `.claude/settings.json` hook chặn được `Edit` vào `docs/reviews/x.md` (thử trong Claude Code), cho phép `src/`.
### E3 — Chạy trọn 1 vòng end-to-end
- `/spec` → `/critique` → `/respond-critique` → (Owner: PLANNED) → `/plan` → `/implement M1` → `/review M1` → `/address-review M1` → `/accept M1`.
- AC: đủ 6 artifact; mỗi finding có ID & bằng chứng; VERDICT xuất hiện ở review & acceptance; ghi lại token/hạn mức tiêu thụ mỗi bước vào `docs/engine-metrics.md`.
### E4 — Song song & IDE
- `scripts/ai/wt.sh M2` chạy Claude thứ hai trên milestone độc lập; layout `zellij --layout .config/zellij-ai.kdl`; VS Code/Cursor ghim `docs/`, GitLens, `core.pager=delta`.
- AC: 2 milestone chạy song song không xung đột file; review M2 không thấy thay đổi của M3.
### E5 — Chốt template
- Sửa kit theo bài học E1–E4, đẩy lên repo template private; ghi CHANGELOG.
- AC: dự án mới khởi tạo trong < 10 phút từ template.

## 6. Rủi ro đã biết
| ID | Rủi ro | Mức | Giảm thiểu |
|---|---|---|---|
| K1 | Cờ CLI của `codex exec` / `agy` khác giả định (chưa xác minh) | Cao | E1 trước mọi việc; mọi lệnh gom trong `_lib.sh` |
| K2 | **Hook chỉ chặn Edit/Write; Driver vẫn ghi được qua Bash** (`echo > docs/reviews/...`) | Trung bình | Thêm matcher `Bash` + kiểm lệnh; hoặc pre-commit hook kiểm tác giả thay đổi file review; hoặc chấp nhận vì mục đích là chống nhầm, không chống cố ý |
| K3 | Khi Claude chạy script qua Bash, sandbox/permission của Claude Code có thể chặn mạng của `codex`/`agy` hoặc timeout dài | Trung bình | Cho phép rõ `Bash(scripts/ai/*)` trong permissions; timeout 15–20 phút; fallback chạy tay ở pane riêng |
| K4 | Reviewer "bịa" finding hoặc nhắc lại finding đã bác | Trung bình | Bắt buộc bằng chứng file:line; Driver kiểm chứng lại trước khi sửa; Implementation notes lưu finding đã bác |
| K5 | Hạn mức gói cạn giữa chừng (đặc biệt Antigravity) | Trung bình | Dự phòng `GEMINI_CMD="gemini -p"` với API key + budget cap; ghi metrics để cân tải |
| K6 | repomix đóng gói lộ secrets vào prompt | Trung bình | `.repomixignore` + secret scan trước khi pack |
| K7 | Worktree review cũ / bẩn | Thấp | `review_worktree` checkout detached mỗi lần; `.ai-tmp/` gitignore |
| K8 | Quy tắc gate thủ công bị bỏ qua khi vội | Thấp | `/implement` tự kiểm STATUS và từ chối |

## 7. Câu hỏi mở cho Owner
1. Ngôn ngữ của AGENTS.md: tiếng Việt (dễ bảo trì) hay tiếng Anh (chính xác, ít token)?
2. Có muốn tự động hoá chuyển trạng thái khi VERDICT = APPROVE + PASS không, hay luôn giữ gate thủ công?
3. Có cần reviewer thứ tư (ví dụ OpenCode qua pilot Ultra, hết hạn 09/01/2027) không?

## 8. Yêu cầu cho reviewer (Fable)
Hãy phản biện độc lập, ưu tiên tìm lý do kế hoạch này **thất bại trong thực tế**. Trả lời theo định dạng finding của AGENTS.md §5 (ID `F-###`, P0–P3, bằng chứng, đề xuất). Tập trung vào:
1. D1–D9: quyết định nào sai hoặc thiếu phương án tốt hơn cho solo dev dùng 3 gói đăng ký?
2. Mô hình quyền ghi (D4, K2): có lỗ hổng nào khiến 2 agent ghi đè nhau hoặc Driver tự "duyệt" mình?
3. `scripts/ai/*.sh`: lỗi shell, xử lý lỗi (`set -euo pipefail` với pipe vào `codex`), quoting, đường dẫn worktree, race khi chạy song song.
4. Prompt trong `critique.sh`, `review.sh`, `accept.sh`: đủ chặt để ra finding có bằng chứng chưa? Có làm tốn token không cần thiết?
5. Kế hoạch E0–E5: thứ tự có hợp lý không, AC có kiểm chứng được không, thiếu bước nào?
6. Chi phí/hạn mức: phân bổ việc giữa 3 gói đã tối ưu chưa?
