# ai-sdlc-kit

Bộ lệnh để dùng nhiều gói AI trên một máy Mac. Bạn tự chọn tài khoản bằng lệnh gõ:

- `clds` — Claude Code bằng tài khoản công ty (SHBVN).
- `cldx` — Claude Code bằng tài khoản cá nhân; Claude tự đẩy việc đọc sang Google Ultra qua `ask-ai`.
- `agyx` — khi Claude hết hạn mức: làm tiếp trong Antigravity CLI, có kèm ngữ cảnh.

**Cài đặt: xem [INSTALL.md](INSTALL.md).**

| Thư mục | Nội dung |
|---|---|
| `delegate/` | `ask-ai`, `ai-handoff` (được cài vào `~/.local/bin`) |
| `setup/` | `install.sh`, `share-accounts.sh` (hai tài khoản dùng chung ngữ cảnh, bộ nhớ, rule), các hàm zsh, đoạn quy tắc cho `CLAUDE.md` / `AGENTS.md` |
| `tests/` | `test-ask.sh`, `test-shell.sh`, `test-share.sh` (chạy bằng CLI giả lập trong `tests/stubs/`) |

## Phần cũ, không còn dùng

Các file sau thuộc thiết kế "review chéo 3 model" (v0.1, v0.2) đã bị bỏ sau khi kiểm chứng; giữ lại làm lịch sử:
`ENGINE-PLAN.md`, `ENGINE-PLAN-v0.2.md`, `FABLE-REVIEW-v0.1.md`, `AGENTS.md`, `CLAUDE.md`, `docs/`, `scripts/ai/`, `.claude/`, `.config/`, `delegate/CLAUDE-snippet.md`.
