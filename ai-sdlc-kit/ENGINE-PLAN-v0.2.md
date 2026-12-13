# ENGINE-PLAN v0.2 — "Compose, don't build"

> Thay thế v0.1 (`ENGINE-PLAN.md`, giữ lại làm lịch sử). Đầu vào: khảo sát thị trường 2026-12-13 + `FABLE-REVIEW-v0.1.md`.
> Trạng thái: DRAFT · chờ Owner chốt quyết định V2-D1.

## 1. Nguyên tắc chọn công cụ
- **Chỉ cài repo ≥ 1.000★** (uy tín, có người bảo trì). Repo < 1k★: chỉ lấy ý tưởng, ghi nguồn.
- Ưu tiên công cụ chính chủ (vendor tự phát hành) cho phần tích hợp với CLI của vendor đó.
- Phần tự viết ("lớp keo") chỉ được tồn tại khi không có repo ≥1k★ nào làm việc đó.

## 2. Stack
| Lớp | Công cụ | ★ | Nhiệm vụ |
|---|---|---|---|
| Vòng đời & artifacts | **OpenSpec** (mặc định) hoặc **Superpowers** — xem V2-D1 | 77k / 337k | idea → proposal/spec → design → tasks → apply → archive, Markdown trong repo |
| Phản biện & review bằng Codex | **openai/codex-plugin-cc** (chính chủ OpenAI) | 36k | `/codex:adversarial-review`, `/codex:review --base`, chỉ đọc, dùng gói ChatGPT |
| Nghiệm thu bằng Gemini | **Lớp keo tự viết** (`scripts/ai/accept.sh`) gọi `agy` | — | Không có repo ≥1k★ nào làm; viết lại theo ý tưởng mục 4 |
| Quy tắc chung | `AGENTS.md` (+ `CLAUDE.md` = `@AGENTS.md`) | — | Quyền ghi, gate, định dạng finding |
| Song song (để sau) | git worktree thủ công; cân nhắc Agent Orchestrator (16k★) khi cần ≥3 agent | — | — |

Loại: BMAD (quá nặng cho solo), spec-kit (README không xác nhận Codex/agy — xem lại nếu docs xác nhận).

## 3. Quyết định chờ Owner
**V2-D1 — Khung vòng đời: OpenSpec hay Superpowers?**
| | OpenSpec | Superpowers |
|---|---|---|
| Artifacts | Rõ ràng: `openspec/changes/<tên>/{proposal,design,tasks}.md`, `specs/` | README không nói rõ nơi lưu plan |
| Hợp codebase có sẵn (ttn_platform) | Thiết kế cho brownfield | Được, nhưng thiên về feature mới |
| Hỗ trợ agy | Chưa xác nhận — **không cần**: agy chỉ đọc file Markdown | Có (`agy plugin install`) |
| Quy trình kỹ thuật | Nhẹ, không ép TDD | Brainstorm → plan → worktree → TDD → review → finish (có sẵn) |
| Rủi ro | Telemetry bật mặc định (tắt: `DO_NOT_TRACK=1`) | Skill tự kích hoạt, khó đoán khi nào chạy; visual companion tải logo (tắt: `SUPERPOWERS_DISABLE_TELEMETRY`) |
| **Đề xuất** | **Chọn** — khớp yêu cầu "mọi kế hoạch là Markdown trong repo, tool nào cũng đọc được" | Phương án thay thế nếu muốn TDD/worktree có sẵn |

Không dùng cả hai cùng lúc (chồng chức năng lập kế hoạch).

## 4. Lớp keo (phần tự viết duy nhất) — thiết kế lại
Ý tưởng mượn (repo < 1k★, ghi nguồn) + finding Fable:
| Ý tưởng | Nguồn | Fable |
|---|---|---|
| `agy --sandbox --mode plan`, cờ trước `-p` (agy 1.5.30 đã xác minh) | model-crosscheck, kiểm thử của ta | F-002 |
| Hash HEAD/index/worktree/untracked trước & sau, lỗi (exit 4) nếu reviewer ghi | cross-model-plan-review | F-002 |
| Quét secret trước khi gửi code cho vendor | model-crosscheck, review-council (gitleaks) | F-014 |
| Preflight đăng nhập (`agy usage`), timeout cứng; agy chưa login sẽ treo chờ OAuth | kiểm thử của ta | F-001 |
| Worktree tạm cho mỗi lần chạy + `trap` dọn | — | F-011 |
| Ghi temp → kiểm non-empty + VERDICT dòng cuối → mới ghi file đích; exit code riêng | — | F-001, F-012 |
| Script tự chạy `TEST_CMD`, đưa output cho reviewer; test đỏ thì không gọi model | — | F-007 |
| Nội dung repo/diff là untrusted trong prompt; script tự tính verdict từ P0/P1 | — | F-012 |
| Tiêu chí nghiệm thu lấy từ tag `plan-approved` (Owner gắn), không từ cây đang sửa | — | F-005 |

Thành phần lớp keo:
- `AGENTS.md`: vai trò, bảng quyền ghi, gate, định dạng finding (giữ từ v0.1, sửa theo F-005, F-015).
- `docs/STATUS.md`: chỉ chứa quyết định của Owner, mỗi gate một dòng (`plan: approved <sha>`, `<change>: accepted <sha>`).
- `scripts/ai/accept.sh` + `_lib.sh` + `doctor.sh` (kiểm 3 CLI đăng nhập bằng gói, không có API key — F-018).
- `scripts/ai/guard-paths.sh` fail-closed bằng jq + git pre-commit hook (F-009).
- `.claude/settings.json`: hook guard, `env` timeout Bash, `permissions.allow` cho script (F-008).

Xoá khỏi kit: `critique.sh`, `review.sh`, `/critique`, `/review`, `/spec`, `/plan`, `/implement`, `/respond-critique` (OpenSpec + codex-plugin-cc đảm nhiệm). `/address-review` giữ dưới dạng ngắn, đọc output của `/codex:review` + acceptance.

## 5. Luồng chạy (với OpenSpec)
| # | Bước | Công cụ | Lệnh |
|---|---|---|---|
| 1 | Ý tưởng → proposal | Claude + OpenSpec | `/openspec-explore` → `/openspec-propose <tên>` |
| 2 | Phản biện thiết kế | Codex | `/codex:adversarial-review` trên proposal/design (commit proposal trước) |
| 3 | Phản biện góc 2 (tùy chọn, đọc nhiều — hợp Ultra) | agy | `scripts/ai/accept.sh --design <tên>` |
| 4 | Owner chốt | Owner | sửa `docs/STATUS.md`, `git tag plan-approved-<tên>` |
| 5 | Triển khai | Claude + OpenSpec | `/openspec-apply-change <tên>` (theo tasks.md) |
| 6 | Review diff | Codex | `/codex:review --base main` |
| 7 | Sửa | Claude | `/address-review <tên>` |
| 8 | Nghiệm thu | agy | `scripts/ai/accept.sh <tên>` → `docs/acceptance/<tên>-<sha>.md` |
| 9 | Merge + archive | Owner + Claude | merge vào main (F-010) → `/openspec-archive-change <tên>` |

Không bật `--enable-review-gate` của codex-plugin-cc (vòng lặp Claude↔Codex dễ cạn hạn mức — chính README cảnh báo).

## 6. Phân bổ hạn mức (F-023)
- Claude (gói Claude): viết code, sửa, điều phối. Không dùng subagent đọc rộng khi agy làm được.
- Codex (gói ChatGPT): phản biện thiết kế (effort cao), review diff (effort trung bình).
- agy (Ultra): việc đọc nhiều — phản biện góc 2, scout codebase trước khi lập kế hoạch, nghiệm thu. Audit toàn repo chỉ ở mốc lớn; mỗi change chỉ audit diff + tiêu chí.

## 7. Kế hoạch triển khai
| Bước | Nơi | Việc | Tiêu chí nghiệm thu |
|---|---|---|---|
| G0 | Cloud | Viết lại lớp keo theo mục 4; test bằng stub: model lỗi/rỗng/không VERDICT, reviewer ghi lén, diff rỗng, test đỏ, guard hook (các ca F-009); `shellcheck` | Mọi ca lỗi exit ≠ 0 và không ghi file đích; shellcheck sạch |
| G1 | Mac | `doctor.sh`: claude/codex/agy đăng nhập bằng gói; không còn biến API key | doctor xanh |
| G2 | Mac, branch `chore/ai-sdlc` của ttn_platform | Cài OpenSpec (`DO_NOT_TRACK=1`), codex-plugin-cc, lớp keo; gộp CLAUDE.md/AGENTS.md có sẵn | `openspec init` xong; `/codex:setup` xanh; guard chặn được ghi vào `docs/acceptance/` |
| G3 | Mac | Chạy trọn luồng mục 5 với một change nhỏ thật của ttn_platform | Đủ artifact; acceptance có VERDICT; một lần nghiệm thu chạy >10 phút từ trong Claude Code không bị cắt |
| G4 | Mac | Ca lỗi thật: agy hết hạn mức / chưa login, Codex lỗi | Script báo lỗi rõ, không ghi file rác |
| G5 | — | Tách lớp keo thành repo template private; xoá `ai-sdlc-kit/` khỏi repo website | Dự án mới cài < 10 phút bằng `init.sh` |

## 8. Rủi ro còn lại
- agy không có chế độ read-only thật → dựa vào `--sandbox --mode plan` + kiểm hash; nếu G3 thấy ghi lén, cân nhắc `sandbox-exec` (macOS).
- Codex/agy đọc được file ngoài repo (`~/.ssh`, `.env` chưa track) dù sandbox chặn ghi → chạy trên worktree snapshot, quét secret.
- OpenSpec và codex-plugin-cc cập nhật nhanh → ghi version đã thử trong `docs/engine-versions.md`.
