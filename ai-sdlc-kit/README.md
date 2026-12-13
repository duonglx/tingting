# AI SDLC kit — Claude Code (driver) · Codex (critic) · Gemini (auditor)
Cài vào dự án mới:
  cp -R AGENTS.md CLAUDE.md docs .claude scripts .config <repo>/ && cat .gitignore.append >> <repo>/.gitignore
  # (tùy chọn) ln -s AGENTS.md GEMINI.md   nếu Antigravity/Gemini không tự đọc AGENTS.md
Kiểm cờ CLI trước lần chạy đầu: `codex exec --help`, `agy --help`. Đổi lệnh qua CODEX_CMD / GEMINI_CMD.
Luồng: /spec → scripts/ai/critique.sh → /respond-critique → /plan → /implement M1 → scripts/ai/review.sh M1
       → /address-review M1 → scripts/ai/accept.sh M1 → Owner sửa docs/STATUS.md → M2 ...
