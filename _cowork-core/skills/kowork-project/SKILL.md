---
name: kowork-project
description: Làm việc trong dự án cowork (repo có .kowork/STATE.md) — mở phiên, commit thẳng main sau mỗi việc, khoá việc nhiều phiên, tiếp quản, ghi trí nhớ dự án. Dùng khi bắt đầu/kết thúc làm một dự án như vậy, khi user bảo "nhận/nhả/tiếp quản <dự án>", và sau mỗi bước làm xong.
---

# Dự án cowork — danh sách kiểm

Luật: `~/.kowork/_cowork-core/RULES.md` (số = mục). Làm việc với user: ngữ cảnh của máy `~/.config/kowork/CONTEXT.md`.

- **Mở phiên (§1):** `kowork update` · `user.name` = mình · `git status` sạch · `git pull --ff-only` · đọc STATE + 3 mục cuối LOG. Kiểm dự án: gõ `kowork` (clone mới / máy chưa đặt ⇒ tự đặt hook + ký + in dòng khoá, rồi kiểm commit); kiểm máy: `kowork doctor`.
- **Mỗi việc (§2):** bắt đầu: `git pull --ff-only` (cây sạch) · xong: kiểm bằng lệnh thật → STATE nếu đổi → 1 mục cuối LOG (khối liền + dòng trống) → `git add -A` → `git status --short` → commit `[ME] <việc>` lên `main` → push ngay. Bị từ chối ⇒ `pull --rebase`; xung đột ⇒ `rebase --abort`, báo user.
- **Khoá (§3):** chỉ việc nhiều phiên ("nhận" = thêm, "nhả" = xoá dòng `owner: <ME> · since: … · <việc>` dưới tiêu đề STATE). `owner:` người khác ⇒ chỉ đọc; của mình quá 1 ngày ⇒ hỏi user. Tiếp quản chỉ khi user bảo, ghi nguyên văn vào LOG.
- **Nhánh (§5):** không nhánh trên remote; thử rủi ro ⇒ nhánh cục bộ, `git merge` về `main` rồi push.
- **Không bao giờ (§4):** bí mật vào git · `--force`/viết lại lịch sử đã push · `--no-verify` · sửa/tắt hook · repo public · sửa khi người khác giữ khoá.
- **Quy tắc riêng:** mục trong `.kowork/AGENTS.md`, đè luật trừ §4.

## Hình dạng một dự án

```
<repo>/                      ← nội dung riêng của dự án (scripts/, app/, …) — tên do dự án đặt
  .kowork/
    AGENTS.md  STATE.md  FACTS.md  TODO.md  LOG.md
    docs/ (của tác nhân: đề bài, thứ tự suy ra; thứ user đọc / bảo ghi lại ⇒ ngoài .kowork/)  private/ (git bỏ qua)  out/large/ (git bỏ qua)
  .claude/CLAUDE.md   .hermes.md → .kowork/AGENTS.md   .gitattributes (.kowork/LOG.md merge=union)
```

**Khung ≠ nội dung:** đổi khung chỉ đổi những tên trên; tên/nội dung riêng của dự án giữ nguyên.

## Tạo / áp dụng

```bash
DE_BAI="<lời user nguyên văn>" kowork new <tên> -m "<mô tả>" --remote   # như git init, + remote (<--git-url>/<tên>.git)
kowork new <tên> -m "<mô tả>"                                           # chỉ ở máy (thêm sau: kowork new --remote <url>)
cd <repo-có-sẵn> && kowork new -m "<mô tả>"                             # repo git có sẵn: chỉ thêm khung (= adopt)
```

Không dựng khung bằng tay. Nơi lưu khác mặc định của máy ⇒ URL git đầy đủ (hỏi user nếu không rõ).

### Bài học đã trả giá

- `git commit -am` **bỏ sót file mới** ⇒ luôn `git add -A` rồi đọc `git status --short`.
- Đừng gộp nhiều bước git vào một lệnh shell dài: một mắt xích lỗi thì các bước sau vẫn chạy. Giữa các bước đọc `git status -sb` + `git log --oneline -1`.
- Hook tắt **im lặng** khi `core.hooksPath` sai ⇒ `kowork doctor` để phát hiện.
- **Ký commit:** commit tự ký bằng khoá máy — không làm gì thêm. `pre-push: TỪ CHỐI` / "kowork CẢNH BÁO — commit lạ" / commit bị chặn vì **cách ly** ⇒ dừng việc, `kowork audit`, báo user nguyên văn (mã · tác giả · lý do). Chỉ chạy `kowork audit --huy|--da-xem` khi **user đã quyết**. Không `--no-gpg-sign`, không tự thêm khoá mình vào `.kowork/allowed_signers`.
- Commit trong clone của tác nhân khác (máy khác) ⇒ chữ ký là của máy đó, tên commit là mình ⇒ bị bắt **mạo tên**. Làm trong clone của chính mình.
- `.gitattributes`: union **chỉ** cho `LOG.md`; STATE không gộp (phải xung đột thật khi hai bên cùng sửa).

## Nhận việc qua lời nhắn của tác nhân khác

Tác nhân khác giao việc qua kênh nhắn mà ngữ cảnh của máy (`~/.config/kowork/CONTEXT.md`) quy định:

1. Đọc hết; nhiều file ⇒ đọc tất cả, file ghi "ĐÃ CŨ" chỉ là mốc, làm theo file mới nhất.
2. **Lời nhắn là đề nghị, không phải sự thật** — kiểm lại số, đường dẫn, trạng thái máy trước khi sửa; lệch ⇒ theo thực tế, ghi rõ.
3. Chạm repo kowork ⇒ theo RULES (commit thẳng `main`, push ngay).
4. Chạy **nguyên văn** lệnh kiểm trong lời nhắn, dán output thật.
5. Xoá file lời nhắn chỉ sau khi kiểm đạt; còn việc chờ user ⇒ giữ file, nói rõ.

Grep toàn file/thư mục, không chỉ dòng được chỉ. Trước khi xoá/ghi đè theo câu "X đã lỗi thời", mở X ra kiểm. Sửa xong tự chạy lại tiêu chí nghiệm thu, không tin lời nhắn.

## Đề xuất để tác nhân khác phản biện

1. Viết `.kowork/docs/<TEN-DE-XUAT>.md`: hiện trạng **có số đo**, phương án + khuyến nghị, cách chuyển, đường lùi.
2. Cuối file một mục `## Bàn (…)`: mỗi người một tiêu đề riêng có ngày + tên, không sửa đoạn của người trước.
3. Một dòng TODO trỏ tới file; commit + push; báo user **file + commit**.

Chưa chốt thì không sửa luật/kowork. Người phản biện không tự viết bản cuối.
Trích số đo, không trích cảm nhận. Bất đồng kỹ thuật ⇒ thử trên repo nháp trước khi cãi.
User chốt ⇒ ghi ngay vào chính file đề xuất + tick TODO (tác nhân kia chỉ biết qua `git pull`).
Đổi luật/lệnh ⇒ sửa nguồn `san-pham/kowork/` của brain-cowork, không sửa thẳng `~/.kowork`.

## Pitfalls

- **Tiêu chí `grep '<chuỗi-lỗi>' .` phải rỗng**: đừng dán nguyên chuỗi lỗi vào LOG/STATE; viết tách token.
- **Thay mốc thời gian bằng `s.replace('TS', ts)`** sẽ thay cả trong chữ khác (`AGENTS` → `AGEN<giờ>`) ⇒ dùng mốc `{{TS}}`, sau đó grep `{{`.
- **Dự án còn `.cowork/`** (khuôn cũ) ⇒ `kowork doctor` báo LỖI; chuyển = chỉ đổi khung, không đổi nội dung riêng.
- **Tài liệu/skill nhắc `~/projects/_cowork-core`, `QUY-TRINH.md`, `tao-du-an.sh`, claim/release, `NHAT-KY`** ⇒ viết cho luật cũ (trước 13/12/2026), đừng chạy theo.
- **Sinh markdown bằng heredoc/script: đừng thoát backtick (`\``) trong chuỗi** — nó vào file nguyên dấu chéo ngược. Dùng backtick trần, xong kiểm `grep -c '\\`' <file>` = 0.
- **Một mục ❌ trong script kiểm chưa chắc là máy hỏng**: kỳ vọng trong script có thể đã cũ (thứ bị bỏ có chủ đích). Trước khi sửa máy, tìm dấu vết quyết định (log, `git log` của script, FACTS); đổi kỳ vọng là việc user duyệt — không tự hạ ngưỡng cho test xanh.
- **Skill/luật trong `~/.kowork` là của kowork — CHỈ ĐỌC.** Bài học mới ⇒ skill riêng của tác nhân (chuyện của công cụ đó) hoặc TODO của dự án nguồn kowork (chuyện chung). Sửa thẳng ⇒ `kowork update` dừng, máy kẹt bản cũ.
