# Hướng dẫn cài đặt trên Mac

Kết quả sau khi cài:

| Lệnh | Dùng cho | Tài khoản |
|---|---|---|
| `cld` | Repo công ty SHBVN | Claude Max (công ty). Không có đường nào sang Google |
| `cldx` | Dự án cá nhân | Claude Ultra (cá nhân). Claude tự đẩy việc đọc sang Google Ultra |
| `agyx` | Dự án cá nhân, khi Claude hết hạn mức | Google Ultra (Antigravity CLI), nối tiếp ngữ cảnh từ Claude |

Thời gian: khoảng 20 phút. Mọi bước chạy trong Terminal (zsh mặc định của macOS).

---

## Bước 0 — Kiểm tra điều kiện

```bash
git --version && python3 --version && claude --version
```

- Thiếu `git` hoặc `python3`: chạy `xcode-select --install`.
- Thiếu `claude` hoặc bản cũ: cài/cập nhật Claude Code (`claude update`). Cần bản mới để hai tài khoản không đăng nhập đè nhau.

## Bước 1 — Cài Antigravity CLI (`agy`)

```bash
curl -fsSL https://antigravity.google/cli/install.sh | bash
```

Script chính thức của Google, cài vào `~/.local/bin/agy`. Mở terminal mới rồi kiểm tra: `agy --version` (đã thử với bản 1.5.30).

## Bước 2 — Gom repo công ty về một thư mục gốc

Chọn MỘT thư mục chứa mọi repo SHBVN, ví dụ `~/work/shbvn`. Chuyển các repo công ty vào đó.
Đây là điều kiện để lớp chặn hoạt động: lệnh phân biệt công ty/cá nhân bằng đường dẫn.

## Bước 3 — Tải bộ cài và chạy

```bash
git clone --depth 1 --branch claude/ecstatic-shannon-dgsuws \
  https://github.com/duonglx/tingting.git ~/ttn-kit

SHBVN_ROOT=~/work/shbvn bash ~/ttn-kit/ai-sdlc-kit/setup/install.sh
```

Thay `~/work/shbvn` bằng thư mục ở Bước 2. Bộ cài:
- đặt `ask-ai` và `ai-handoff` vào `~/.local/bin/`;
- tạo `~/.config/ai-accounts.zsh` (các lệnh `cld`, `cldx`, `agyx`);
- thêm 3 dòng vào cuối `~/.zshrc`;
- tạo `~/.claude-shbvn/` và `~/.claude-personal/` (kèm quy tắc uỷ thác trong `~/.claude-personal/CLAUDE.md`).

Không đụng tới `~/.claude` hiện có. Chạy lại nhiều lần không bị trùng.

## Bước 4 — Mở terminal MỚI và kiểm tra

```bash
whence -w cld cldx agyx      # cả ba phải là "function"
whence ask-ai ai-handoff     # phải in ra đường dẫn trong ~/.local/bin
```

## Bước 5 — Đăng nhập tài khoản công ty

```bash
cd ~/work/shbvn/<một-repo>
cld
```

Trong Claude Code: `/login` → chọn tài khoản Claude Max của công ty. Gõ `/status` để xác nhận đúng tài khoản.

## Bước 6 — Đăng nhập tài khoản cá nhân

```bash
cd ~/<một-repo-cá-nhân>
cldx
```

Trong Claude Code: `/login` → tài khoản Claude Ultra cá nhân. Gõ `/status` để xác nhận.
Gõ `/memory` để xác nhận file `~/.claude-personal/CLAUDE.md` (quy tắc uỷ thác) đã được nạp.

> Hai thư mục cấu hình mới trống: plugin, MCP, cài đặt cũ trong `~/.claude` không tự chuyển sang. Cài lại những gì cần trong từng lệnh.

## Bước 7 — Đăng nhập Google Ultra

```bash
agy            # lần đầu sẽ mở trình duyệt để đăng nhập; đăng nhập xong gõ /quit
agy usage      # xem hai đồng hồ hạn mức: Gemini và Claude
agy models     # xem tên các model tài khoản bạn có
```

Nếu danh sách có Claude Opus và bạn muốn `agyx` mặc định dùng nó, thêm vào cuối `~/.zshrc`:

```bash
export AGY_CLAUDE_MODEL="<tên chính xác từ agy models>"
```

## Bước 8 — Thử uỷ thác (bằng tay trước)

Trong một repo cá nhân:

```bash
AI_DELEGATE=personal ask-ai gemini "Liệt kê các module chính của repo này và nhiệm vụ từng cái"
```

Phải nhận được câu trả lời có trích dẫn `file:dòng`. Rồi thử lớp chặn trong một repo công ty:

```bash
cd ~/work/shbvn/<một-repo> && AI_DELEGATE=personal ask-ai gemini "test"
# phải in: BLOCKED: repo thuộc SHBVN ...
```

## Bước 9 — Cho Claude tự gọi không cần hỏi quyền

Tạo (hoặc sửa) `~/.claude-personal/settings.json`:

```json
{
  "permissions": { "allow": ["Bash(ask-ai:*)"] }
}
```

Thử trong `cldx`: *"Khảo sát xem luồng đăng nhập của repo này đi qua những file nào. Hỏi Gemini trước."*
Claude phải gọi `ask-ai gemini ...`, rồi mở lại các dòng được trích để kiểm.

## Bước 10 — Chuẩn bị từng repo cá nhân

Trong mỗi repo cá nhân muốn dùng đường dự phòng:

1. Dán nội dung `~/ttn-kit/ai-sdlc-kit/setup/AGENTS-snippet.md` vào `AGENTS.md` (tạo mới nếu chưa có). `agy` tự đọc file này.
2. Để Claude dùng chung quy tắc: trong `CLAUDE.md` thêm dòng `@AGENTS.md`.

## Bước 11 — Thử đường dự phòng

Trong repo cá nhân vừa làm việc với `cldx`:

```bash
agyx
```

`agy` mở ra, đọc ngữ cảnh, tóm tắt việc đang dở trong 5 dòng và chờ bạn xác nhận.

## Bước 12 — (Tuỳ chọn) Làm tiếp từ điện thoại

```bash
agy remote-control start     # chạy một lần; cài dịch vụ nền
agy remote-control status
```

Giữ Mac thức và có mạng. Khi Claude hết hạn mức: trên điện thoại mở `antigravity.google.com`, đăng nhập tài khoản Google Ultra, chọn máy Mac, mở repo, gõ **"làm tiếp việc của Claude"**.

---

## Dùng hằng ngày

| Tình huống | Làm gì |
|---|---|
| Việc công ty | `cd` vào repo SHBVN → `cld` |
| Việc cá nhân | `cd` vào repo → `cldx` |
| Claude Ultra hết hạn mức, đang ngồi máy | `agyx` |
| Claude Ultra hết hạn mức, đang ở xa | Trang Antigravity trên điện thoại → "làm tiếp việc của Claude" |
| Quay lại Claude sau khi dùng agy | Commit trước, rồi `cldx` và bảo Claude đọc `git log` + diff |
| Xem hạn mức | `/usage` trong Claude Code · `agy usage` |

## Xử lý sự cố

| Hiện tượng | Nguyên nhân / cách sửa |
|---|---|
| `cld: thư mục này không nằm dưới ...` | Repo chưa nằm trong `SHBVN_ROOT`. Chuyển repo, hoặc chạy lại bộ cài với `SHBVN_ROOT` đúng |
| Gõ `claude` bị nhắc dùng `cld`/`cldx` | Cố ý, để không dùng nhầm tài khoản. Muốn bỏ: xoá dòng `claude() {...}` cuối `~/.config/ai-accounts.zsh` |
| `cldx` lại đòi đăng nhập sau khi đăng nhập `cld` | Claude Code bản cũ dùng chung Keychain. Cập nhật: `claude update` |
| `ask-ai`: `chưa đăng nhập` (exit 5) | Chạy `agy` một lần để đăng nhập |
| `ask-ai`: `BLOCKED` (exit 6) | Đang ở repo công ty, hoặc không chạy trong phiên `cldx` |
| `ask-ai` treo lâu | `agy` giới hạn 9 phút mỗi lần gọi. Hỏi câu hẹp hơn |
| `ask-ai`: `đã thay đổi file` (exit 4) | `agy` đã ghi file dù được yêu cầu chỉ đọc. Xem `git status`, hoàn tác nếu cần |
| `agyx` chỉ có trạng thái git, không có hội thoại | Thiếu `python3`, hoặc repo chưa từng mở bằng `cldx` |

## Giới hạn cần biết

- **App Claude trên desktop và extension trong IDE không đi qua `cld`/`cldx`.** Chúng dùng cấu hình mặc định; tự kiểm tài khoản đang đăng nhập ở đó.
- **Lớp chặn dựa trên đường dẫn.** Repo SHBVN nằm ngoài `SHBVN_ROOT` sẽ không được nhận ra. Trang điều khiển từ xa của Antigravity mở được mọi thư mục: đừng mở repo công ty từ đó.
- **Chưa thử với tài khoản thật.** Bộ này đã test bằng CLI giả lập và zsh 5.9 trên Linux. Các bước 5–12 là lần chạy thật đầu tiên; báo lại chỗ nào không khớp.

## Gỡ cài đặt

1. Xoá 3 dòng dưới chú thích `# AI accounts (cld / cldx)` trong `~/.zshrc`.
2. Xoá `~/.config/ai-accounts.zsh`, `~/.local/bin/ask-ai`, `~/.local/bin/ai-handoff`.
3. (Nếu muốn) `agy remote-control stop`; xoá `~/.claude-shbvn`, `~/.claude-personal` sau khi `/logout` trong từng lệnh.
