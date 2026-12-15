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

## Bước 11 — (Tuỳ chọn) Hai tài khoản dùng chung ngữ cảnh, bộ nhớ và rule

Mặc định `clds` và `cldx` có hai thư mục cấu hình tách nhau, nên đổi tài khoản là mất lịch sử hội thoại, bộ nhớ tự động và rule mức người dùng. Bước này gộp các phần đó về `~/.claude-shared` để tài khoản nào cũng làm tiếp được việc của tài khoản kia.

Thoát hết các phiên Claude Code, rồi chạy thử trước (không đổi gì, chỉ in ra sẽ làm gì):

```bash
bash ~/ttn-kit/ai-sdlc-kit/setup/share-accounts.sh --dry-run
```

Đọc kết quả; nếu ổn thì làm thật:

```bash
bash ~/ttn-kit/ai-sdlc-kit/setup/share-accounts.sh
```

| Phần | Sau khi chạy |
|---|---|
| Lịch sử hội thoại, bộ nhớ tự động (`projects/`), điểm khôi phục file (`file-history/`) | Dùng chung |
| `rules/`, `skills/`, `agents/`, `commands/` mức người dùng | Dùng chung |
| `CLAUDE.md` mức người dùng | Dùng chung: sửa ở `~/.claude-shared/CLAUDE.md` |
| `CLAUDE.md`, `.claude/` trong repo | Vốn đã dùng chung |
| `settings.json` | Vẫn riêng; script chỉ thêm 2 dòng quyền ghi bộ nhớ vào `permissions.allow` |
| Đăng nhập, plugin, MCP | Vẫn riêng từng tài khoản |

Script tự bảo vệ dữ liệu như sau:

- Không xoá gì. Thư mục và file gốc được đổi tên thành `<tên>.bak-<thời điểm>`.
- Mỗi thư mục chỉ bị đổi tên sau khi đã đối chiếu từng file với bản gộp (dòng `Đối chiếu N mục: thiếu 0`).
- Dừng nếu còn phiên Claude Code đang chạy, nếu thiếu dung lượng đĩa, hoặc nếu chưa có `~/.claude-shbvn` / `~/.claude-personal`.
- Chạy lại nhiều lần không sao; bị ngắt giữa chừng thì chạy lại là tiếp tục.
- Nếu cùng một dự án đã có bộ nhớ ở cả hai tài khoản: bản của `cldx` là bản chính, bản của `clds` nằm cạnh với đuôi `.from-shbvn`. Mở Claude trong dự án đó và bảo nó gộp lại.

Cách dùng sau khi gộp:

```bash
cldx -c                  # làm tiếp hội thoại gần nhất của thư mục này, dù tài khoản nào tạo ra
clds -r                  # chọn một hội thoại cũ từ danh sách
clds -c --fork-session   # tách nhánh mới từ hội thoại gần nhất (khi bên kia còn đang mở nó)
```

> **Đã thử trên Claude Code thật** (bản 2.1.347, Linux, chế độ `-p`): tạo hội thoại và bộ nhớ ở một thư mục cấu hình, chạy script, rồi ở thư mục cấu hình kia `-c` làm tiếp đúng hội thoại đó, đọc được bộ nhớ cũ, ghi bộ nhớ mới không bị hỏi quyền, và bên này đọc lại được. `CLAUDE.md` chung, `rules/`, `skills/`, `agents/` đều được nạp ở cả hai. Script qua 34 trường hợp test (`tests/test-share.sh`) trên bash 5.2 và bash 3.2 (bản macOS dùng).
>
> **Chưa thử:**
> - macOS thật (đã thử cú pháp bash 3.2, chưa thử các lệnh `cp`, `find`, `du`, `df` bản macOS).
> - Mở lại hội thoại bằng tài khoản **khác** tài khoản đã tạo ra nó (các lần thử trên dùng cùng một tài khoản). Nếu `-c` báo lỗi khi đổi tài khoản, dùng tạm: `cldx "$(ai-handoff --print)"`.
> - Giao diện tương tác (các lần thử dùng `claude -p`).
>
> **Cần biết:**
> - Cách này dựa trên symlink, tài liệu chính thức không nhắc tới. Bản cập nhật Claude Code sau này có thể làm khác đi.
> - Đừng mở **cùng một hội thoại** ở hai terminal cùng lúc: tài liệu nói tin nhắn có thể bị mất. Hai terminal hai tài khoản thì mỗi bên một hội thoại riêng; bộ nhớ và rule vẫn chung.
> - Làm tiếp một hội thoại dài bằng tài khoản khác thì lượt đầu tiên phải đọc lại toàn bộ ngữ cảnh (bộ đệm không dùng chung giữa hai tài khoản), tốn một phần hạn mức. Gõ `/compact` trước khi đổi để giảm.
> - Quyền `Bash(ask-ai:*)` ở Bước 7 muốn có ở `clds` thì thêm vào `~/.claude-shbvn/settings.json`.
> - Hoàn tác: xoá symlink (ví dụ `rm ~/.claude-shbvn/projects`, lệnh này chỉ xoá liên kết) rồi đổi tên thư mục `.bak-…` về tên cũ.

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
| Đổi sang tài khoản còn hạn mức, làm tiếp việc đang dở | `cldx -c` hoặc `clds -c` (cần Bước 11) |
| Hai terminal, hai tài khoản, cùng dự án | Mỗi bên một hội thoại; bộ nhớ và rule chung (cần Bước 11) |
| Xem hạn mức | `/usage` trong Claude Code · `agy usage` |

## Cần biết

- **Uỷ thác tự động chỉ có trong `cldx`**, vì quy tắc nằm ở `~/.claude-personal/CLAUDE.md`. Phiên `clds` không có quy tắc này nên Claude không tự gọi Gemini. Sau Bước 11, quy tắc nằm ở `~/.claude-shared/CLAUDE.md` và áp dụng cho cả hai lệnh (khi đó code trong phiên `clds` cũng được gửi sang tài khoản Google của bạn).
- **`agyx` lấy hội thoại từ phiên `cldx` hoặc phiên mặc định (`~/.claude`)**. Sau phiên `clds`, `agyx` chỉ có trạng thái git (trừ khi đã làm Bước 11). Phiên cloud không để lại bản ghi trên Mac.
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

Xoá 3 dòng dưới chú thích `# AI accounts` trong `~/.zshrc`; xoá `~/.config/ai-accounts.zsh`, `~/.local/bin/ask-ai`, `~/.local/bin/ai-handoff`. Nếu muốn: `agy remote-control stop`, và xoá `~/.claude-shbvn`, `~/.claude-personal`. Nếu đã làm Bước 11 thì lịch sử và bộ nhớ nằm ở `~/.claude-shared`.
