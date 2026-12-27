# RULES — luật cowork

Dự án cowork = repo git có `.kowork/` (AGENTS · STATE · FACTS · TODO · LOG). Nhiều tác nhân, nhiều máy, làm chung qua git.
`ME` = `git config user.name` = `<tác-nhân>@<máy>`, đặt trong từng repo (`kowork install` đặt); dùng cho `[ME]` ở đầu tiêu đề, LOG, `owner:`. Tên + email trên commit (tác giả và người commit) có thể khác: `kowork config --name … --email …` rồi `kowork signers name`; không đổi `user.name`. Làm việc với user (bí mật, xoá, việc phải hỏi): theo ngữ cảnh của máy `~/.config/kowork/CONTEXT.md`.

## Thay đổi gần đây
- 2026-12-27 — **người commit (committer) cũng đứng tên đã đăng ký**: `kowork config --name … --email …`, rồi trong mỗi dự án máy đó chạy `kowork signers name` ⇒ dòng khoá trong `.kowork/allowed_signers` thành `<tên> … <khoá> <tác-nhân>@<máy> <email>`; từ commit sau trên git chỉ hiện tên + email đó, sai là push bị chặn. `kowork` tự đặt `committer.name`/`committer.email` theo danh sách (đừng tự đặt). Dự án tạo mới có sẵn. Đầu tiêu đề vẫn `[<tác-nhân>@<máy>]`. Thay câu "committer vẫn là `<tác-nhân>@<máy>`" ở mục dưới.
- 2026-12-27 — **tên + email hiện trên commit**: `kowork config --name "<tên>" --email <email>` (hoặc `KOWORK_NAME` / `KOWORK_EMAIL` trong `~/.config/kowork/config` rồi `kowork install`) ⇒ áp cho mọi dự án kowork của máy, cả dự án sau này; `-` = về mặc định. Chỉ đổi tác giả + email; committer vẫn là `<tác-nhân>@<máy>` vì chữ ký so theo tên đó ⇒ đừng đặt `GIT_COMMITTER_NAME`/`committer.name`. Trước đây `--email` không áp cho dự án đã có. `doctor` báo khi biến môi trường / git global đè.
- 2026-12-23 — **`Host` của `KOWORK_GIT_HOST` nằm trong file `Include` cũng nhận**: kowork hỏi `ssh -G` thay vì tự đọc `~/.ssh/config` ⇒ tách cấu hình ssh ra nhiều file được. `Host` đó phải có `HostName`.
- 2026-12-14 — **bỏ lệnh `kowork adopt`**: áp kowork cho repo git có sẵn ⇒ đứng ở gốc repo, `kowork new [-m "<mô tả>"] [--remote <url>]` (cùng việc: quét bí mật, thêm khung, giữ lịch sử). Gõ `kowork adopt` chỉ in hướng dẫn này (mã 2).
- 2026-12-14 — **`kowork state`**: đọc STATE + 3 mục cuối LOG **từ máy chủ** (`git fetch` + `git show origin/main:…`) — không đổi cây làm việc, không cần pull. Dùng khi nghi bản đang đọc đã cũ.
- 2026-12-14 — **pull trước mỗi việc**: RULES §2 — trước khi bắt đầu mỗi việc (cây sạch) `git pull --ff-only`, không chỉ lúc mở phiên. `kowork update` in dòng `GIT` cho dự án có commit mới trên máy chủ chưa kéo về / chưa push / sửa chưa commit.
- 2026-12-13 — **`.kowork/` hay nội dung dự án**: `.kowork/` (kể cả `docs/`) = chỗ của tác nhân, user hiếm khi đọc — đề bài/yêu cầu ban đầu + bản tổng hợp, thứ tác nhân tự suy ra để làm việc. Thứ user cần đọc, nội dung làm việc của dự án, và điều user **yêu cầu ghi lại vào dự án** ⇒ ngoài `.kowork/` (chỗ ghi ở AGENTS "Nội dung dự án"), trừ khi user nói khác. Khuôn AGENTS có thêm dòng "Nội dung dự án".
- 2026-12-13 — **`kowork new` như `git init`**: `kowork new [<thư-mục>] [-m "<mô tả>"] [--remote [<url>]]` — thư mục đang đứng / thư mục đó, đặt ở đâu cũng được, tên = tên thư mục. Có file ⇒ chỉ commit khung; repo git ⇒ áp kowork (= `adopt`); đã kowork ⇒ đặt + kiểm. Không `--remote` ⇒ chỉ ở máy (thêm sau bằng `kowork new --remote <url>`). Remote có nội dung: cùng lịch sử ⇒ push tiếp, khác / thư mục mới ⇒ dừng, chỉ cách. Bỏ cách gọi cũ `new <tên> "<mô tả>" [local|<url>]`.
- 2026-12-13 — **cài không cần `--agent`**: thiếu tên tác nhân vẫn cài phần máy; dự án chưa đặt. Lệnh cần tên báo + hướng dẫn: `kowork config --agent <tác-nhân>@<máy>` hoặc sửa `~/.config/kowork/config` (`KOWORK_AGENT=…`) rồi `kowork install`. `kowork check` (chỉ đọc) vẫn chạy.
- 2026-12-13 — **dự án ở đâu cũng được**: máy nhớ danh sách dự án `~/.config/kowork/repos` (new/join/adopt ghi); `doctor`/`install` kiểm theo danh sách (+ quét thư mục mặc định). **Đã clone sẵn ở bất cứ đâu ⇒ `cd` vào, gõ `kowork`**: máy chưa đặt cho dự án ⇒ tự đặt hook, tên commit (tên cá nhân ⇒ đổi thành `<tác-nhân>@<máy>`), ký, ghi danh sách, in dòng khoá; rồi `check`. `install` chạy trong dự án ⇒ đặt luôn dự án đó. Clone đứng tên **tác nhân khác** ⇒ không đụng, chỉ báo.
- 2026-12-13 — **khoá ssh khai báo đúng chỗ**: `--git-key` chỉ dùng cho repo cùng máy chủ **và** cùng nhóm/org với `--git-url` (trước đây: mọi repo cùng máy chủ ⇒ repo org khác push lỗi "Repository not found"). Repo lỡ bị gắn ⇒ `doctor` báo, `install` gỡ.
- 2026-12-13 — **file giữ chỗ / file mẫu**: `.gitkeep`, `.keep`, `.env.example|.sample|.template|.dist` không bị chặn theo **tên** (kể cả trong `secrets/`); **nội dung** vẫn bị quét như mọi file. Giá trị mẫu trong file mẫu nên viết `<điền …>` để không giống bí mật thật.
- 2026-12-13 — **tách `check` / `doctor`**: `kowork check [<dự-án>]` (hoặc `kowork` trong dự án) chỉ kiểm **dự án**: không phải kowork ⇒ báo; có ⇒ commit nào không đến từ máy đã cài kowork (cả commit trên máy chủ). Kiểm **máy** (bản cũ của `check`) ⇒ `kowork doctor`. `kowork update` chạy `doctor`, đứng trong dự án thì chạy thêm `check`.
- 2026-12-13 — **ký commit**: mỗi máy một khoá ký (`~/.config/kowork/signing_key`, `install` tạo), mọi commit trong dự án tự ký. Danh sách khoá hợp lệ `.kowork/allowed_signers` (chủ dự án: `kowork signers init|add|remove`). Kiểm: `pre-push` **chặn** commit không ký hợp lệ; `post-merge`/`post-rewrite` **cảnh báo + cách ly** (commit mới bị chặn tới khi user xử lý); `kowork` (không tham số, trong dự án) = `kowork audit` kiểm cả lịch sử; repo trên GitHub ⇒ workflow mở Issue. User xử lý: `kowork audit --huy <mã>` (revert) / `--da-xem <mã> "<lý do>"`.
- 2026-12-13 — **hook cảnh báo khi pull**: `post-merge` + `post-rewrite` quét commit vừa kéo về (bí mật, commit không dạng `[tác-nhân@máy]` = người push có thể chưa cài kowork) ⇒ CẢNH BÁO, báo user ngay. Bộ quét dùng chung `hooks/kowork-scan.sh`.
- 2026-12-13 — **`kowork config`**: xem thiết lập + ngữ cảnh (không tham số), hoặc đổi (`--context`, `--git-url`…) sau khi cài; `install` chỉ còn cho lần cài đầu / sửa máy.
- 2026-12-13 — **`~/.kowork` không nhận commit**: hook chặn commit trong bản kowork đã cài (bản phát hành); đổi kowork ⇒ sửa ở repo nguồn rồi phát hành. `kowork check` kiểm việc chặn này.
- 2026-12-13 — **`kowork uninstall`**: không `--yes` ⇒ chỉ liệt kê; `--yes` ⇒ gỡ thiết lập trong repo + tệp của kowork, giữ dự án và ngữ cảnh (`--all` xoá cả ngữ cảnh).
- 2026-12-13 — **ngữ cảnh là một file thật** `~/.config/kowork/CONTEXT.md`: `install --context <file|"chữ">` chép nội dung vào (không liên kết); đã có nội dung khác ⇒ hỏi trước khi ghi đè (`--yes` khi không terminal). Liên kết cũ tự đổi thành bản chép; bỏ khoá `KOWORK_CONTEXT`.
- 2026-12-13 — **ngữ cảnh ra `~/.config/kowork/CONTEXT.md`** (cạnh `config`): `~/.kowork` chỉ còn code, `kowork update` không đụng thiết lập máy. `.claude/CLAUDE.md` import đường mới. **`kowork adopt`**: áp kowork cho repo git có sẵn (thêm khung, không đổi nội dung).
- 2026-12-13 — **nhiều người, nhiều ngữ cảnh**: thứ tự RULES > AGENTS của dự án > CONTEXT của máy; chủ dự án quyết chuyện chung; AGENTS có mục "Người trong dự án"; `kowork join <url-git>` để tham gia dự án có sẵn (chỉ cần quyền vào repo đó, không cần token).
- 2026-12-13 — **bỏ hết lối cũ**: kowork chỉ còn khung `.kowork/` (AGENTS · STATE · FACTS · TODO · LOG), luật `RULES.md`, ngữ cảnh `CONTEXT.md`, khuôn `template/`, skill `kowork-project`/`kowork-new`, tạo dự án bằng `kowork new`. Không còn tên cũ, liên kết tương thích, đọc cấu hình cũ hay mục "Chuyển tiếp". Mục mới "Khung và nội dung": đổi khung không đổi tên/nội dung riêng của dự án. Luật cũ (nhận/nhả qua nhánh) chỉ còn là lịch sử, không nằm trong repo này.

## 1. Mở phiên
`kowork update` → `git config user.name` = `ME` (sai/trống ⇒ dừng, báo user) → `git status` sạch (lạ ⇒ dừng, hỏi user) → `git pull --ff-only` (lỗi ⇒ dừng, báo user; in **kowork CẢNH BÁO** ⇒ báo user ngay; repo **cách ly** ⇒ dừng việc, `kowork audit`, báo user — user quyết) → đọc `.kowork/STATE.md` + 3 mục cuối `LOG.md` (nghi bản đang đọc đã cũ giữa phiên ⇒ `kowork state`).

## 2. Mỗi việc một commit, push ngay
**Trước khi bắt đầu mỗi việc** (cây sạch): `git pull --ff-only` — lấy việc bên kia vừa đẩy, ít xung đột (lỗi / CẢNH BÁO ⇒ như §1).
Làm xong: kiểm bằng lệnh thật → STATE nếu đổi (Đang làm · Bước tiếp) → thêm 1 mục cuối LOG → `git add -A` → `git status --short` (chỉ file của việc này) → `git commit -m "[ME] <việc>"` → `git push` ngay, không gom.
- Push bị từ chối ⇒ `git pull --rebase`; xung đột ⇒ `git rebase --abort`, dừng, báo user.
- LOG tự gộp (`.gitattributes`: `.kowork/LOG.md merge=union`) — mỗi mục một khối liền, cuối có dòng trống. STATE **không** tự gộp: hai bên cùng sửa phải xung đột.

## 3. Khoá — chỉ cho việc nhiều phiên
Việc kéo dài nhiều phiên ⇒ commit đầu thêm dòng ngay dưới tiêu đề STATE: `owner: <ME> · since: <date '+%F %H:%M'> · <việc>`; xong ⇒ xoá dòng đó ở commit cuối. Việc trong một phiên không cần khoá.
- `owner:` là người khác ⇒ **chỉ đọc**. Nghi bỏ dở ⇒ hỏi user, không tự lấy. Tiếp quản chỉ khi user bảo — ghi nguyên văn lời user vào LOG.
- `owner:` là mình từ phiên trước ⇒ làm tiếp; `since` quá 1 ngày ⇒ hỏi user trước.

## 4. Không bao giờ — quy tắc riêng của dự án cũng không đè được
- Bí mật vào git (chỉ ghi *tên · nơi lưu · dùng làm gì*). Dữ liệu nhạy cảm ⇒ `.kowork/private/` (git bỏ qua).
- Viết lại lịch sử đã push (`--force`, `push -f`, rebase commit đã push) · `--no-verify` · sửa/tắt hook · commit không ký (`--no-gpg-sign`) · tự thêm khoá mình vào `.kowork/allowed_signers` · tự `kowork audit --huy/--da-xem` khi user chưa quyết.
- Repo công khai: tạo repo luôn chọn **private**; nghi public ⇒ báo user, không tự đổi.
- Sửa dự án đang có khoá của người khác.

## 5. Không nhánh trên remote
Không nhánh `work/…`, không `merge --no-ff`, không commit claim/release — lịch sử git là lịch sử. Thử việc rủi ro ⇒ nhánh **cục bộ**, không push; xong `git merge` về `main` rồi push.

## 6. Hook
`core.hooksPath` của từng repo cowork = `~/.kowork/_cowork-core/hooks` (`kowork install`/`new` đặt). Trỏ sai ⇒ git **không báo**, hook tắt im lặng ⇒ máy mới / nghi hook tắt ⇒ `kowork doctor`; đổi chỗ kowork ⇒ `kowork install` lại.
Hook: `pre-commit` (bí mật · repo cách ly · chưa đặt ký) · `pre-push` (chữ ký) · `post-merge`/`post-rewrite` (commit vừa kéo về: bí mật + chữ ký ⇒ cảnh báo + cách ly).
**Ký commit:** commit hợp lệ = ký bằng khoá có trong `.kowork/allowed_signers` *đáng tin* (bản do commit hợp lệ ghi) **và** tên ký = tên người commit (dòng khoá có email ⇒ email cũng phải khớp). Commit trước mốc bật ký không kiểm. Commit lạ đã vào lịch sử ⇒ không xoá được: user chọn huỷ (`git revert`) hoặc chấp nhận, ghi ở `.kowork/da-xem`; có bí mật ⇒ đổi bí mật trước.

---

## Ghi trí nhớ dự án
| File | Ghi gì |
|---|---|
| STATE | (dòng `owner:` nếu có) · Đang làm (2–4 dòng) · Bước tiếp (đánh số) · Đang chạy dở (+ cách kiểm) · Không được làm — người lạ đọc là làm tiếp được |
| FACTS | "Sự thật": `sự thật · ngày · lệnh kiểm` (sai ⇒ sửa dòng). "Quyết định": `ngày · ai · quyết định · lý do` |
| TODO | `- [ ]` việc chờ; xong ⇒ `[x]` hoặc xoá |
| LOG | Chỉ thêm cuối: `### <date '+%F %H:%M'> [ME] <việc>` + kết quả kiểm. Không sửa mục cũ |

- Giờ lấy từ `date`, sự thật kèm lệnh kiểm, kết quả là output thật — không đoán.
- Dữ liệu 3 mức: **bí mật** ngoài dự án · **nhạy cảm** `.kowork/private/` · còn lại vào git. File lớn ⇒ `.kowork/out/large/` (git bỏ qua).
- **Tóm lại: thứ chỉ dành cho tác nhân mới để trong `.kowork/`; còn lại để ngoài.**
- **`.kowork/` là chỗ của tác nhân — user hiếm khi đọc.** Gồm: đề bài nguyên văn + yêu cầu ban đầu của user và bản tác nhân tổng hợp/suy luận từ đó; những gì tác nhân **tự suy ra** (từ yêu cầu, từ việc làm) để phục vụ mình và tác nhân khác — đặc tả, kế hoạch, hướng đi, đề xuất để phản biện (dài ⇒ `.kowork/docs/<TÊN>.md`, trỏ tới từ AGENTS).
- **Ngoài `.kowork/` = nội dung dự án:** thứ **user cần đọc**, nội dung **cần để làm việc** của dự án, và mọi thứ user **yêu cầu ghi lại vào dự án** trong lúc làm (hướng dẫn, ghi chú, báo cáo, tài liệu) — trừ khi user nói khác. Đặt ở chỗ AGENTS ghi ("Nội dung dự án"; chưa ghi ⇒ chọn thư mục hợp lý, ghi vào AGENTS, báo user). Phân vân ⇒ ngoài `.kowork/`.
- **Khung và nội dung.** *Khung* = những tên kowork quy định: thư mục `.kowork/` và 5 file (AGENTS · STATE · FACTS · TODO · LOG), các thư mục con `docs/` · `private/` · `out/`, cùng `.kowork/allowed_signers`, `.kowork/da-xem`, `.gitattributes`, `.gitignore` (phần của `template/`), `.claude/CLAUDE.md`, `.hermes.md`, `.github/workflows/kowork-ky.yml`. Mọi tên khác là **nội dung riêng của dự án**, kể cả file trong `.kowork/docs/` và mọi thứ ngoài `.kowork/`. Đổi khung (luật, `template/`) chỉ đổi phần khung, **không đổi tên hay nội dung** của phần riêng; muốn đổi phần riêng ⇒ user nói rõ cho dự án đó. Chỉ sửa đường dẫn trỏ tới khung.
- **Quy tắc riêng** của dự án: mục trong `.kowork/AGENTS.md`, đè luật này trừ §4; mỗi quy tắc ghi đè gì + vì sao + 1 dòng Quyết định ở FACTS.

## Nhiều người, nhiều ngữ cảnh
- **Thứ tự:** RULES (§4 không ai đè) > `.kowork/AGENTS.md` của dự án (chuyện **chung**: chủ dự án, thành viên, ngôn ngữ, quy ước) > `CONTEXT.md` của máy (chuyện **riêng**: làm việc với người của mình, máy mình, bí mật của mình). Mỗi máy một `CONTEXT.md`; dự án không giả định ngữ cảnh của máy nào.
- **"user" = người của tác nhân đó.** Việc ảnh hưởng chung tới dự án ⇒ chủ dự án quyết (AGENTS "Người trong dự án"): ghi câu hỏi vào TODO, báo người của mình; không tự quyết theo ngữ cảnh máy mình.
- **Không chép** nội dung `CONTEXT.md`, thông tin máy hay người của mình vào dự án, ngoài cái dự án thật sự cần.
- **Tham gia dự án có sẵn:** `kowork join <url-git>` — chỉ cần quyền pull/push repo đó (khoá ssh, deploy key…), không cần token, không cần khai nơi lưu. Dự án đã bật ký ⇒ gửi chủ dự án dòng khoá (`kowork signers`), **chờ được thêm rồi mới commit**; xong tự thêm mình vào "Người trong dự án".

## Git gặp sự cố
| Tình huống | Làm |
|---|---|
| `pull --ff-only` từ chối | Bản cục bộ có commit chưa push ⇒ `git log origin/main..main`; của mình ⇒ `pull --rebase` rồi push; lạ ⇒ báo user |
| Xung đột khi `pull --rebase` | `git rebase --abort`, báo user kèm `git status` |
| `Permission denied (publickey)` | Khoá máy này chưa có quyền ⇒ báo user (public key + fingerprint) |
| `pre-push: TỪ CHỐI` (chữ ký) | Commit của mình chưa ký ⇒ `kowork install`, ký lại commit **chưa push** (lệnh in trong lỗi); không rõ ⇒ báo user |
| `kowork CẢNH BÁO — commit lạ` / cách ly | Dừng, `kowork audit`, báo user (mã · tác giả · lý do). User quyết: `kowork audit --huy <mã>` hoặc `--da-xem <mã> "<lý do>"` |
| `Host key verification failed` | Máy chưa biết host key ⇒ so fingerprint với trang chính thức của máy chủ rồi thêm |
