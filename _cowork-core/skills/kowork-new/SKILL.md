---
name: kowork-new
description: Tạo dự án mới theo khuôn cowork (kowork). Dùng khi user bảo "tạo/khởi tạo dự án <tên>", "dự án mới", hoặc "áp kowork cho repo có sẵn".
---

# Tạo dự án cowork

Luôn dùng lệnh, không dựng khung bằng tay:
```bash
DE_BAI="<lời user nguyên văn>" ~/.kowork/kowork new <tên> "<mô tả một dòng>" [local|<url-git-đầy-đủ>]
```
- Tên commit, thư mục dự án, nơi đặt mặc định lấy từ `~/.config/kowork/config`. Báo "Chưa khai báo tên tác nhân" / "chưa trỏ tới core" ⇒ `kowork install --agent <tác-nhân>@<máy>` (hỏi user nếu không chắc tên).
- Nơi lưu: bỏ trống ⇒ nơi lưu mặc định của máy (`KOWORK_GIT_URL`); user nói nơi khác ⇒ URL git đầy đủ (repo rỗng, private); "cục bộ/không remote" ⇒ **local**. Không rõ ⇒ hỏi user.
- Lệnh tạo `<thư mục dự án>/<tên>`, bật ký commit (`.kowork/allowed_signers` = khoá máy này; remote GitHub ⇒ thêm workflow kiểm chữ ký), commit khởi tạo, push. Thêm thành viên: họ chạy `kowork signers`, gửi dòng khoá ⇒ `kowork signers add "<dòng>"`. Lỗi token / push ⇒ đưa nguyên văn cho user.
- **Repo có sẵn** (đang có code, user muốn làm theo kowork) ⇒ không dùng `new`: `~/.kowork/kowork adopt <thư-mục> "<mô tả>"` — thêm khung, không đổi nội dung; dừng/lỗi ⇒ đưa nguyên văn cho user. Xong ⇒ điền AGENTS (Dự án, Đề bài, Người trong dự án).
- Xong: kiểm `git -C <thư mục dự án>/<tên> ls-remote origin` (nếu có remote) → điền Đề bài (AGENTS), Bước tiếp theo (STATE) → commit + push (RULES §2).
