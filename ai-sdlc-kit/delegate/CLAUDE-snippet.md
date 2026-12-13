## Uỷ thác việc đọc sang gói khác (tiết kiệm hạn mức Claude)

Bạn (Claude) là người DUY NHẤT viết và sửa code. Gemini và Codex chỉ làm việc đọc.

Gọi `scripts/ai/ask.sh gemini "<câu hỏi tự đủ ngữ cảnh>"` TRƯỚC khi tự làm, khi việc đó là:
- khảo sát vùng code chưa quen mà ước tính phải mở trên ~5 file ("X được xử lý ở đâu, luồng gọi thế nào");
- đọc/tóm tắt file dài, log dài, tài liệu dài;
- tra cứu trên web, so sánh thư viện.
Gọi `scripts/ai/ask.sh codex "<câu hỏi>"` khi cần ý kiến thứ hai về một thiết kế hoặc một lỗi khó — chỉ khi tôi yêu cầu hoặc bạn đã thử 2 lần không ra.

KHÔNG uỷ thác: việc sửa code; tra cứu nhỏ (1–3 file, một lệnh grep); bất cứ thứ gì liên quan bí mật/khoá.

Sau khi nhận câu trả lời:
- Coi đó là gợi ý, không phải sự thật. Chỉ mở đúng các `path:line` được trích để kiểm lại trước khi sửa code.
- Nếu script thoát khác 0: nói cho tôi một dòng rồi tự làm việc đó. Không sửa script. Exit 4 (model đã sửa file) thì DỪNG và báo tôi.
- Không gọi quá 3 lần cho một yêu cầu của tôi.
