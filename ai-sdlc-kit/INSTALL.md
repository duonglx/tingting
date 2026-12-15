# Hướng dẫn cài đặt trên Mac

Bạn tự chọn tài khoản bằng lệnh gõ. Không có kiểm tra thư mục nào.

| Lệnh | Tài khoản | Ghi chú |
|---|---|---|
| `clds` | Claude Max (SHBVN) | Claude Code bình thường |
| `cldx` | Claude Ultra (XOM) | Claude tự đẩy việc đọc sang Google Ultra để đỡ tốn hạn mức Claude |
| `agyx` | Google Ultra (Antigravity CLI) | Làm tiếp khi Claude hết hạn mức, có kèm ngữ cảnh phiên Claude gần nhất |

Thời gian: khoảng 15 phút. Mọi bước chạy trong Terminal (zsh).

## Bước 0 — Kiểm tra điều kiện

```bash
git --version && python3 --version && claude --version
```

Thiếu `git` hoặc `python3`: chạy `xcode-select --install`. Cập nhật Claude Code: `claude update` (cần bản mới để hai tài khoản không đăng nhập đè nhau).

## Bước 1 — Cài Antigravity CLI (`agy`)

```bash
curl -fsSL https://antigravity.google/cli/install.sh | bash
```

Mở terminal mới, kiểm tra: `agy --version`.

## Bước 2 — Tải bộ cài và chạy

```bash
git clone --depth 1 --branch claude/ecstatic-shannon-dgsuws \
  https://github.com/duonglx/tingting.git ~/ttn-kit
bash ~/ttn-kit/ai-sdlc-kit/setup/install.sh
```

Bộ cài: đặt `ask-ai`, `ai-handoff` vào `~/.local/bin/`; tạo `~/.config/ai-accounts.zsh` (các lệnh `clds`, `cldx`, `agyx`); thêm 3 dòng vào cuối `~/.zshrc`; tạo `~/.claude-shbvn/` và `~/.claude-personal/` (kèm quy tắc uỷ thác trong `~/.claude-personal/CLAUDE.md`). Không đụng tới `~/.claude` hiện có.

## Bước 3 — Mở terminal MỚI và kiểm tra

```bash
whence -w clds cldx agyx     # cả ba phải là "function"
whence ask-ai ai-handoff     # phải in ra đường dẫn trong ~/.local/bin
```

## Bước 4 — Đăng nhập hai tài khoản Claude

```bash
clds     # → /login bằng tài khoản Claude Max (SHBVN) → /status để xác nhận → thoát
cldx     # → /login bằng tài khoản Claude Ultra (XOM)  → /status để xác nhận
```

Trong `cldx`, gõ `/memory` để xác nhận file `~/.claude-personal/CLAUDE.md` đã được nạp.

> Hai thư mục cấu hình mới trống: plugin, MCP, cài đặt cũ trong `~/.claude` không tự chuyển sang. Cài lại những gì cần trong từng lệnh.

## Bước 5 — Đăng nhập Google Ultra

```bash
agy            # lần đầu mở trình duyệt để đăng nhập; xong thì thoát
agy usage      # xem hai đồng hồ hạn mức: Gemini và Claude
agy models     # xem tên các model
```

Nếu có Claude Opus và muốn `agyx` mặc định dùng nó, thêm vào cuối `~/.zshrc`:

```bash
export AGY_CLAUDE_MODEL="<tên chính xác từ agy models>"
```

## Bước 6 — Thử uỷ thác bằng tay

Trong một repo bất kỳ:

```bash
ask-ai gemini "Liệt kê các module chính của repo này và nhiệm vụ từng cái"
```

Phải nhận được câu trả lời có trích dẫn `file:dòng`.

## Bước 7 — Cho Claude tự gọi không cần hỏi quyền

Tạo `~/.claude-personal/settings.json` (nếu đã có thì chỉ thêm mục vào danh sách `allow`):

```json
{ "permissions": { "allow": ["Bash(ask-ai:*)"] } }
```

Thử trong `cldx`: *"Khảo sát xem luồng đăng nhập của repo này đi qua những file nào. Hỏi Gemini trước."*
Claude phải gọi `ask-ai gemini ...`, rồi mở lại các dòng được trích để kiểm.

## Bước 8 — Thử làm tiếp bằng Google Ultra

Trong repo vừa làm việc với `cldx`:

```bash
agyx
```

`agy` mở ra, tóm tắt việc đang dở trong 5 dòng và chờ bạn xác nhận. `agyx --fresh` mở không kèm ngữ cảnh.

## Bước 9 — (Tuỳ chọn) Làm tiếp từ điện thoại

1. Chạy một lần: `agy remote-control start` (cài dịch vụ nền). Giữ Mac thức và có mạng.
2. Dán nội dung `~/ttn-kit/ai-sdlc-kit/setup/AGENTS-snippet.md` vào `AGENTS.md` của repo muốn dùng (`agy` tự đọc file này). Để Claude dùng chung: thêm dòng `@AGENTS.md` vào `CLAUDE.md`.
3. Khi Claude hết hạn mức: trên điện thoại mở trang điều khiển của Antigravity, chọn máy Mac, mở repo, gõ **"làm tiếp việc của Claude"**.

> Địa chỉ trang điều khiển (`antigravity.google.com`) lấy từ hướng dẫn bên thứ ba; nếu không đúng, xem thông tin `agy remote-control status` in ra.

## Bước 10 — (Tuỳ chọn) Mỗi lệnh debug bằng một profile Chrome

Claude Code không có cờ hay cài đặt nào để chọn profile Chrome. Theo tài liệu chính thức (<https://code.claude.com/docs/en/chrome>), thứ quyết định là **tài khoản Claude mà extension đang đăng nhập**: extension phải cùng tài khoản và cùng tổ chức (organization) với phiên Claude Code, nếu khác thì báo `Browser extension is not connected`. Email Google của profile Chrome không liên quan.

1. Trong `cldx` gõ `/status`, ghi lại tài khoản và dòng `Organization`. Làm tương tự trong `clds`.
2. Mở profile Chrome dành cho việc cá nhân → bấm biểu tượng extension Claude → nếu đang đăng nhập tài khoản khác thì đăng xuất, rồi đăng nhập **đúng tài khoản Claude của `cldx`**.
3. Mở profile Chrome dành cho SHBVN → đăng nhập extension bằng **đúng tài khoản Claude của `clds`**.
4. Trong `cldx` gõ `/chrome` → chọn bật mặc định ("Enabled by default"). Làm lại trong `clds`. Sau đó gõ `/chrome` trong từng lệnh để kiểm tra dòng `Status`.
5. Thử: mở cả hai profile Chrome, trong `cldx` bảo Claude "mở tab example.com" và xem tab hiện ở cửa sổ nào; lặp lại với `clds`.

Nếu Claude hỏi chọn trình duyệt thì chọn đúng cửa sổ; đổi lại bằng `/chrome`. Tắt cho một phiên: `cldx --no-chrome`.

> Chưa thử trên máy thật, và tài liệu không nói rõ ba điểm: (a) cài đặt "bật mặc định" có lưu riêng theo `clds`/`cldx` không; (b) hai profile của cùng một Chrome có hiện thành hai mục riêng khi chọn trình duyệt không; (c) chạy `clds` và `cldx` cùng lúc có giành nhau kết nối không. File cấu hình kết nối (`~/Library/Application Support/Google/Chrome/NativeMessagingHosts/com.anthropic.claude_code_browser_extension.json`) dùng chung cho mọi profile và được ghi lại khi đổi thư mục cấu hình; nếu mất kết nối sau khi đổi giữa `clds` và `cldx`, thoát hẳn Chrome rồi mở lại.
>
> Bật Chrome mặc định làm mỗi phiên tốn thêm hạn mức vì công cụ trình duyệt luôn được nạp. Muốn tiết kiệm: để tắt, khi cần thì chạy `cldx --chrome`.

## Bước 11 — (Tuỳ chọn) Hai tài khoản dùng chung bộ nhớ của một dự án

Theo tài liệu chính thức (<https://code.claude.com/docs/en/memory>):

| Loại | Nằm ở đâu | `clds` và `cldx` có dùng chung không |
|---|---|---|
| `CLAUDE.md`, `.claude/rules/`, `CLAUDE.local.md` | Trong thư mục repo | Có sẵn, không cần làm gì |
| Bộ nhớ tự động (auto memory) | `<thư mục cấu hình>/projects/<repo>/memory/` | Không. Mỗi lệnh một thư mục riêng |
| Lịch sử hội thoại | `<thư mục cấu hình>/projects/…/*.jsonl` | Không |

Để bộ nhớ tự động của **một repo** dùng chung, đặt `autoMemoryDirectory` trong file cài đặt cục bộ của repo đó (cả hai lệnh đều đọc file này):

```bash
cd <repo>
mkdir -p .claude ~/.claude-shared-memory/"$(basename "$PWD")"
```

Tạo (hoặc thêm khoá vào) `.claude/settings.local.json`:

```json
{ "autoMemoryDirectory": "~/.claude-shared-memory/<tên-repo>" }
```

Sau đó gõ `/memory` trong cả `clds` và `cldx` để xem thư mục auto memory đã trỏ về cùng một chỗ chưa. Bộ nhớ cũ nằm ở `~/.claude-personal/projects/<repo>/memory/` và `~/.claude-shbvn/projects/<repo>/memory/`; muốn giữ thì chép các file `.md` sang thư mục mới.

> - Đừng commit `.claude/settings.local.json`.
> - Không đặt khoá này trong `settings.json` của `~/.claude-shbvn` hay `~/.claude-personal`: tài liệu không nói Claude Code có tự tách thư mục con theo từng dự án hay không, nên có thể mọi dự án bị trộn chung một bộ nhớ.
> - Tài liệu không nói gì về hai thư mục cấu hình cùng ghi một thư mục bộ nhớ. Tránh mở `clds` và `cldx` cùng lúc trên cùng repo.
> - Nếu `permissions.blockReadsOutsideWorkingDirectories` đang bật thì đường dẫn do file trong repo chỉ định sẽ không được dùng.
> - Chưa thử trên máy thật.

---

## Dùng hằng ngày

| Tình huống | Làm gì |
|---|---|
| Việc SHBVN | `clds` |
| Việc cá nhân | `cldx` |
| Muốn đỡ tốn Claude cho việc đọc nhiều | Trong `cldx` Claude tự gọi; hoặc nhắc "hỏi Gemini trước" |
| Claude hết hạn mức, đang ngồi máy | `agyx` |
| Claude hết hạn mức, đang ở xa | Trang Antigravity trên điện thoại → "làm tiếp việc của Claude" |
| Quay lại Claude sau khi dùng agy | Commit trước, rồi mở lại Claude và bảo đọc `git log` + diff |
| Xem hạn mức | `/usage` trong Claude Code · `agy usage` |

## Cần biết

- **Uỷ thác tự động chỉ có trong `cldx`**, vì quy tắc nằm ở `~/.claude-personal/CLAUDE.md`. Phiên `clds` không có quy tắc này nên Claude không tự gọi Gemini. Muốn `clds` cũng tự uỷ thác: chép file đó sang `~/.claude-shbvn/CLAUDE.md` (khi đó code trong phiên `clds` sẽ được gửi sang tài khoản Google của bạn).
- **`agyx` lấy hội thoại từ phiên `cldx` hoặc phiên mặc định (`~/.claude`)**. Sau phiên `clds`, `agyx` chỉ có trạng thái git. Phiên cloud không để lại bản ghi trên Mac.
- **Ngữ cảnh `agyx` gửi sang Google gồm 12 tin nhắn cuối.** Nếu từng dán khoá/mật khẩu vào Claude, dùng `agyx --fresh`.
- **App Claude trên desktop và extension trong IDE không đi qua `clds`/`cldx`**; chúng dùng cấu hình mặc định `~/.claude`.
- **Chưa thử với tài khoản thật.** Đã test bằng CLI giả lập trên zsh 5.9 (`tests/test-ask.sh`, `tests/test-shell.sh`). Các bước 4–9 là lần chạy thật đầu tiên.

## Xử lý sự cố

| Hiện tượng | Cách sửa |
|---|---|
| `cldx` đòi đăng nhập lại sau khi đăng nhập `clds` | Claude Code bản cũ dùng chung Keychain. Chạy `claude update` |
| `ask-ai`: `chưa đăng nhập` (exit 5) | Chạy `agy` một lần để đăng nhập |
| `ask-ai` chạy lâu | Mỗi lần gọi tối đa 9 phút. Hỏi câu hẹp hơn |
| `ask-ai`: `đã thay đổi file` (exit 4) | `agy` đã ghi file dù được yêu cầu chỉ đọc. Xem `git status` |
| Muốn hỏi model Claude của gói Google thay vì Gemini | `ASK_MODEL="<tên từ agy models>" ask-ai gemini "..."` |
| `Browser extension is not connected` | Extension trong profile Chrome đó đăng nhập tài khoản/tổ chức Claude khác với phiên đang chạy. So với `/status`, xem Bước 10 |
| `agyx` chỉ có trạng thái git | Thiếu `python3`, hoặc repo chưa có phiên `cldx` nào trên máy này |

## Gỡ cài đặt

Xoá 3 dòng dưới chú thích `# AI accounts` trong `~/.zshrc`; xoá `~/.config/ai-accounts.zsh`, `~/.local/bin/ask-ai`, `~/.local/bin/ai-handoff`. Nếu muốn: `agy remote-control stop`, và xoá `~/.claude-shbvn`, `~/.claude-personal`.
