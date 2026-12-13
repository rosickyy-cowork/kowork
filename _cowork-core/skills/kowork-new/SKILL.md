---
name: kowork-new
description: Tạo dự án mới theo khuôn cowork (kowork). Dùng khi user bảo "tạo/khởi tạo dự án <tên>", "dự án mới", hoặc "áp kowork cho repo có sẵn".
---

# Tạo dự án cowork

Luôn dùng lệnh, không dựng khung bằng tay:
```bash
cd <chỗ muốn đặt dự án>      # user nói; không rõ ⇒ hỏi (mặc định của máy: KOWORK_PROJECTS)
DE_BAI="<lời user nguyên văn>" ~/.kowork/kowork new <tên> -m "<mô tả một dòng>" [--remote [<url-git>]]
```
Như `git init`: `kowork new` (không tên) ⇒ thư mục đang đứng. Tên dự án = tên thư mục.
- Tên commit, thư mục dự án, nơi đặt mặc định lấy từ `~/.config/kowork/config`. Báo "Chưa khai báo tên tác nhân" / "chưa trỏ tới core" ⇒ `kowork install --agent <tác-nhân>@<máy>` (hỏi user nếu không chắc tên).
- Remote: không `--remote` ⇒ chỉ ở máy (thêm sau: `kowork new --remote <url>` trong dự án); `--remote` trống ⇒ `<KOWORK_GIT_URL>/<tên>.git`; user nói nơi khác ⇒ URL đầy đủ (repo rỗng, private). Remote đã có nội dung ⇒ lệnh dừng và in việc nên làm (clone + `kowork` / `kowork new`) ⇒ đưa user. Không rõ ⇒ hỏi user.
- Lệnh tạo thư mục (chưa có), bật ký commit (`.kowork/allowed_signers` = khoá máy này; remote GitHub ⇒ thêm workflow kiểm chữ ký), commit khởi tạo, push. Thêm thành viên: họ chạy `kowork signers`, gửi dòng khoá ⇒ `kowork signers add "<dòng>"`. Lỗi token / push ⇒ đưa nguyên văn cho user.
- **Repo có sẵn** (đang có code, user muốn làm theo kowork) ⇒ `cd` vào gốc repo, `~/.kowork/kowork new -m "<mô tả>"` (= `adopt`) — thêm khung, không đổi nội dung, giữ lịch sử; dừng/lỗi ⇒ đưa nguyên văn cho user. Xong ⇒ điền AGENTS (Dự án, Đề bài, Người trong dự án).
- Xong: kiểm `git -C <thư-mục> ls-remote origin` (nếu có remote) → điền Đề bài (AGENTS), Bước tiếp theo (STATE) → commit + push (RULES §2).
