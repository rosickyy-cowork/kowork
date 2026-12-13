---
name: kowork-project
description: Làm việc trong dự án cowork (repo có .kowork/STATE.md) — mở phiên, commit thẳng main sau mỗi việc, khoá việc nhiều phiên, tiếp quản, ghi trí nhớ dự án. Dùng khi bắt đầu/kết thúc làm một dự án như vậy, khi user bảo "nhận/nhả/tiếp quản <dự án>", và sau mỗi bước làm xong.
---

# Dự án cowork — danh sách kiểm

Luật: `~/.kowork/_cowork-core/RULES.md` (số = mục). Làm việc với user: ngữ cảnh của máy `~/.config/kowork/CONTEXT.md`.

- **Mở phiên (§1):** `kowork update` · `user.name` = mình · `git status` sạch · `git pull --ff-only` · đọc STATE + 3 mục cuối LOG.
- **Mỗi việc (§2):** kiểm bằng lệnh thật → STATE nếu đổi → 1 mục cuối LOG (khối liền + dòng trống) → `git add -A` → `git status --short` → commit `[ME] <việc>` lên `main` → push ngay. Bị từ chối ⇒ `pull --rebase`; xung đột ⇒ `rebase --abort`, báo user.
- **Khoá (§3):** chỉ việc nhiều phiên ("nhận" = thêm, "nhả" = xoá dòng `owner: <ME> · since: … · <việc>` dưới tiêu đề STATE). `owner:` người khác ⇒ chỉ đọc; của mình quá 1 ngày ⇒ hỏi user. Tiếp quản chỉ khi user bảo, ghi nguyên văn vào LOG.
- **Nhánh (§5):** không nhánh trên remote; thử rủi ro ⇒ nhánh cục bộ, `git merge` về `main` rồi push.
- **Không bao giờ (§4):** bí mật vào git · `--force`/viết lại lịch sử đã push · `--no-verify` · sửa/tắt hook · repo public · sửa khi người khác giữ khoá.
- **Quy tắc riêng:** mục trong `.kowork/AGENTS.md`, đè luật trừ §4.
