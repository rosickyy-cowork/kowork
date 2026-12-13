<!--
VÍ DỤ ngữ cảnh của máy — chép ra, sửa thành của bạn:
  kowork config --context <file của bạn>       # chép nội dung file vào ~/.config/kowork/CONTEXT.md
  kowork config --context "Trả lời tiếng Việt. ..."    # hoặc truyền thẳng chữ
  (lúc cài lần đầu: kowork install --agent … --context … cũng được)
Đã có nội dung khác ⇒ kowork hỏi trước khi ghi đè (không terminal ⇒ cần --yes). Sửa tay ~/.config/kowork/CONTEXT.md cũng được.
Mọi dự án đọc ~/.config/kowork/CONTEXT.md (CLAUDE.md của dự án import đường này). kowork update không bao giờ đụng file này.

Ngữ cảnh khác luật: RULES.md là luật chung (ai dùng kowork cũng như nhau); file này là chuyện của RIÊNG bạn —
bạn là ai, máy nào, việc gì phải hỏi. Vì vậy nó không nằm trong kowork.
• Giữ ngắn: tác nhân đọc file này mỗi phiên. Chỉ ghi điều dùng cho MỌI dự án; việc của một dự án ⇒ AGENTS.md của dự án đó.
• Không ghi bí mật: chỉ *tên · nơi lưu · dùng làm gì · hạn*.
• Nhiều máy: để bản gốc trong một repo git riêng của bạn; sửa xong ⇒ mỗi máy `git pull` rồi `kowork config --context <file>` để chép lại.
• Phần trong <...> là chỗ điền; xoá các khối chú thích này khi xong.
-->
# CONTEXT — làm việc với user (mọi tác nhân, mọi máy, mọi dự án)

Đọc file này trước mọi việc. Điều gì dùng chung cho mọi tác nhân ⇒ ghi vào đây.

## 1. Cách làm việc
<!-- Ngôn ngữ, giọng văn, độ dài tài liệu, cách báo kết quả, khi nào dừng hỏi. -->
- Trả lời bằng **<ngôn ngữ>**. Tài liệu gọn, chỉ giữ thứ dùng lại được.
- Kiểm bằng lệnh thật trước khi nói "xong"; báo đúng kết quả, kể cả khi lỗi. Lỗi 2 lần cùng nguyên nhân ⇒ dừng, báo user.
- Làm đúng phần được giao; việc khác ⇒ ghi TODO hoặc hỏi. Thiếu quyền/công cụ ⇒ báo user, không tự cài.
- Quyết định thuộc về user ⇒ đề xuất **một** phương án kèm lý do, rồi hỏi.

## 2. Bí mật
<!-- Kho bí mật của bạn và sổ theo dõi token (chỉ ghi chỗ, không ghi giá trị). -->
- **Không bao giờ** in, ghi, commit giá trị: token, mật khẩu, khoá riêng, webhook, nội dung `.env`. Chỉ ghi *tên · nơi lưu · dùng làm gì · hạn*.
- User đưa bí mật **qua file**, không dán vào chat. So hai bí mật bằng sha256 / độ dài — không in giá trị.
- File chứa bí mật: quyền `600`. Kho chính: **<trình quản lý mật khẩu, vd Bitwarden / 1Password / pass>**.
- Sổ theo dõi token/khoá: **<repo/file sổ>** — tạo/thu hồi/đổi chỗ lưu ⇒ cập nhật sổ.

## 3. Xoá và backup
<!-- Nơi backup lâu dài của bạn. -->
- Xoá = **2 bước**: (1) kiểm có gì đang dùng (cron, service, symlink, app) và đây có phải bản duy nhất không → báo user; (2) user đồng ý mới xoá.
- Backup tạm khi sửa ⇒ thư mục tạm của phiên; cần giữ lâu ⇒ **<nơi backup, vd ổ NAS / bucket>**. Không để `*.bak` rải rác.

## 4. Phải hỏi user trước
<!-- Những thứ đụng vào là đau: hệ thống, máy của người khác, thiết bị nhà, máy chủ production. -->
- Sửa cấu hình hệ thống (`fstab`, systemd, cron, firewall); mọi thứ cần `sudo` (máy **<tên>** không có sudo ⇒ soạn lệnh để user chạy).
- **<dịch vụ quan trọng, vd máy chủ production, nhà thông minh>**; SSH vào **<máy nhạy cảm>**.
- File/dự án của **tác nhân khác** ⇒ không sửa; nhắn qua **<kênh nhắn, vd file `~/.messages/nhan-<tác-nhân>-<việc>.md`>**.

## 5. Bản đồ máy
<!-- Mỗi máy một dòng: tên ngắn tác nhân dùng để gọi, vai trò, cách vào. Không ghi mật khẩu. -->
| Máy | Vai trò | Vào |
|---|---|---|
| <laptop> | máy của user | — |
| <may-chu> (<IP>) | chạy tác nhân **<tên tác nhân>** | `ssh <alias>` |
| <nas> | lưu trữ, backup | — |

Hạ tầng chi tiết: **<repo/tài liệu hạ tầng>**.

## 6. Repo và nơi đặt dự án
<!-- Nơi lưu dự án mặc định = KOWORK_GIT_URL trong ~/.config/kowork/config; ghi ở đây để tác nhân hiểu vì sao. -->
- Dự án cowork mặc định ở **<máy chủ git + nhóm/org, vd GitHub org `ten-org`>**, repo **private**; push bằng **<tài khoản bot / khoá ssh nào>**.
- Dự án dính hạ tầng riêng ⇒ **<git nội bộ, nếu có>**.
- Dự án mới **luôn** tạo bằng `kowork new` — không dựng khung bằng tay.
