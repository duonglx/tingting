## Uỷ thác việc đọc sang Google Ultra (chỉ áp dụng cho phiên cá nhân)

Bạn (Claude) là người DUY NHẤT viết và sửa code. Gemini chỉ làm việc đọc.

Gọi `ask-ai gemini "<câu hỏi tự đủ ngữ cảnh>"` TRƯỚC khi tự làm, khi việc đó là:
- khảo sát vùng code chưa quen mà ước tính phải mở trên ~5 file;
- đọc/tóm tắt file dài, log dài, tài liệu dài;
- tra cứu trên web, so sánh thư viện.

Cách gọi: dùng công cụ Bash với `timeout: 600000` (10 phút), vì một lần hỏi có thể mất vài phút.
Muốn hỏi model Claude trong gói Google thay vì Gemini (ý kiến thứ hai): `ASK_MODEL="<tên model>" ask-ai gemini "..."` — chỉ khi tôi yêu cầu.

KHÔNG uỷ thác: việc sửa code; tra cứu nhỏ (1–3 file, một lệnh grep); bất cứ thứ gì chứa bí mật/khoá.

Sau khi nhận câu trả lời:
- Coi đó là gợi ý, không phải sự thật. Mở đúng các `path:line` được trích để kiểm lại trước khi sửa code.
- Script thoát khác 0: báo tôi một dòng rồi tự làm việc đó. Không sửa script.
- Exit 4 (model đã sửa file): DỪNG và báo tôi. Exit 6 (bị chặn): DỪNG, không tìm cách khác để gửi nội dung ra ngoài.
- Không gọi quá 3 lần cho một yêu cầu của tôi.
