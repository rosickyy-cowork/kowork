# kowork — bộ cowork mang đi đâu cũng được

Cowork = nhiều tác nhân (Claude Code, Hermes, Codex…) cùng làm một dự án qua git, theo cùng một bộ luật.
Repo này gồm **lệnh `kowork`** và thư mục luật **`_cowork-core/`**. Mỗi dự án là một repo git riêng — **lưu ở git nào cũng được** — chỉ chứa context của chính nó (`.kowork/` 5 file).

```
kowork/
├── kowork              lệnh: install · config · update · new · join · check · audit · signers · uninstall · help
├── lib/                code của lệnh
└── _cowork-core/       luật + quy trình (dự án trỏ vào đây)
    ├── RULES.md            luật 6 điều: mở phiên, commit thẳng main, khoá, cấm, nhánh, hook
    ├── template/           khung dự án mới
    ├── hooks/              chặn bí mật (pre-commit) · kiểm chữ ký (pre-push) · cảnh báo + cách ly khi pull
    ├── skills/             kowork-project, kowork-new
    └── CONTEXT.example.md  ví dụ ngữ cảnh của máy — sửa thành của bạn rồi install --context
```

## Cài đặt
```bash
git clone https://github.com/rosickyy-cowork/kowork.git ~/.kowork      # repo công khai, không cần tài khoản
~/.kowork/kowork install --agent <tác-nhân>@<máy> --context <file|"chữ"> [--git-url <nơi-lưu-dự-án-mới>]
```
- **Tối thiểu:** không cần tham số nào — thiếu `--agent` vẫn cài phần máy (kowork, lệnh, khoá ký, cấu hình) nhưng **chưa đặt gì cho dự án**; lệnh nào cần tên (`kowork` trong dự án, `new`, `join`, `signers`) sẽ báo và chỉ cách đặt: `kowork config --agent <tác-nhân>@<máy>`, hoặc thêm dòng `KOWORK_AGENT=<tác-nhân>@<máy>` vào `~/.config/kowork/config` rồi `kowork install`. Nên có: `--agent` + `--context`. `--git-url` và token chỉ cần khi máy **tạo** dự án; máy chỉ **tham gia** dự án có sẵn thì không (xem "Tham gia dự án").
- **Tên tác nhân** phải phân biệt được giữa mọi người cùng làm (nó nằm trong mỗi commit): vd `claude@may-cua-an`.
- **Tên + email hiện trên commit** (tuỳ chọn): `kowork config --name "<tên>" --email <email>` ⇒ áp cho mọi dự án kowork của máy, cả dự án tạo sau; `-` ⇒ về mặc định (`<tác-nhân>@<máy>`, `<tác-nhân>@<máy>.local`). Dự án tạo sau: cả **tác giả** lẫn **người commit** (committer) đứng tên đó. Dự án đã có: tác giả đổi ngay, người commit đổi khi máy đó chạy `kowork signers name` trong dự án — lệnh ghi bảng khớp vào danh sách ký (`<tên> … <khoá> <tác-nhân>@<máy> <email>`), từ đó sai tên hoặc email là push bị chặn. Tên dùng cho người commit phải là một chữ liền không dấu; tên khác chỉ hiện ở tác giả. Biến `GIT_AUTHOR_*`/`GIT_COMMITTER_*` và `author.*`/`committer.*` ở git global đè được cấu hình này ⇒ `kowork doctor` báo.
- **Ngữ cảnh của máy**: **một file duy nhất** `~/.config/kowork/CONTEXT.md` (quyền 600) — mô tả bạn: ngôn ngữ, bí mật để đâu, việc phải hỏi, bản đồ máy, nơi đặt repo. Mẫu: `_cowork-core/CONTEXT.example.md`.
  - `--context <file>` hoặc `--context "<chữ>"` ⇒ **chép nội dung** vào file đó (không liên kết). Đường dẫn không tồn tại ⇒ báo lỗi, không coi là chữ.
  - File đã có nội dung khác ⇒ cảnh báo, in khác biệt, hỏi `Ghi đè? [y/N]`; không có terminal (tác nhân chạy) ⇒ không ghi, cần thêm `--yes`. Sửa tay file đó cũng được.
- Clone chỗ khác cũng được: `install` tự cài vào **`~/.kowork`** (chỗ cố định mọi dự án trỏ tới), bản tải về xoá được.
- `install` tạo: cấu hình `~/.config/kowork/config` (không bí mật) · lệnh `~/.local/bin/kowork` · hook + tên commit (+ khoá ssh) cho mọi repo cowork trong thư mục dự án · liên kết ngữ cảnh. Commit thử token giả phải bị hook chặn.
- **Máy chủ git nào cũng được** — `--git-url` là tiền tố nơi lưu: `git@github.com:org` · `git@gitlab.com:nhom` · `ssh://git@host:2222/org` · `local`. Dự án `x` ⇒ `<tiền-tố>/x.git`.
- Tuỳ chọn khác: `--git-host <Host>` (tên Host trong `~/.ssh/config` dùng thay máy chủ của `--git-url` — **chỉ khi máy có Host đó**, không có ⇒ dùng máy chủ trong URL) · `--git-user <tài-khoản>` (kiểm lời chào ssh) · `--git-key <khoá-ssh>` (dùng khi đi thẳng tới máy chủ trong URL: đặt `core.sshCommand`, **không cần `~/.ssh/config`**) · `--git-token-file <file>` (tự tạo repo — hiện máy chủ GitHub) · `--projects <thư-mục>` (chỗ mặc định cho `new`/`join`, mặc định `~/projects` — dự án ở chỗ khác vẫn dùng được: gõ `kowork` trong đó). Chạy lại bao nhiêu lần cũng được; không sudo, không đụng git global, không ghi đè tên tác nhân khác.


## Xem / đổi thiết lập
`kowork config` — chỉ **xem**: thiết lập máy (tên tác nhân, nơi lưu, khoá, token…) và ngữ cảnh (có/chưa, số dòng). Không ghi gì.
`kowork config --<tuỳ chọn> <giá trị>` — đổi, cùng tuỳ chọn như `install` (không truyền = giữ nguyên), rồi kiểm và đặt lại hook/tên commit cho các dự án. Vd: `kowork config --context <file|"chữ">` (đã có nội dung khác ⇒ hỏi trước khi ghi đè), `kowork config --git-url git@gitlab.com:nhom`.
`install` chỉ cần cho lần cài đầu (hoặc sửa máy khi `check` báo lỗi).
## Cập nhật luật
**Kéo về có commit lạ** (người push chưa cài kowork, hoặc trông giống bí mật) ⇒ hook `post-merge`/`post-rewrite` in CẢNH BÁO ngay sau `git pull` / `git pull --rebase` (không chặn được — đã vào lịch sử; báo user, đổi bí mật). `~/.kowork` là **bản phát hành**: hook chặn mọi commit ở đó (sửa ở repo nguồn rồi phát hành). `kowork update` — pull `~/.kowork`, in commit mới + dòng "Thay đổi gần đây" của RULES, kiểm lại máy (fetch mọi dự án song song; dự án nào có commit mới trên máy chủ chưa kéo về / commit chưa push / sửa chưa commit ⇒ in dòng `GIT`), đứng trong dự án thì kiểm thêm dự án. Có sửa chưa commit / không pull được ⇒ dừng. **Không đụng thiết lập của máy**: mọi thứ của máy nằm ở `~/.config/kowork/` (`config`, `CONTEXT.md`), `~/.kowork` chỉ có code. Mở phiên dự án nào cũng chạy lệnh này trước.

## Tạo dự án — như `git init`
`kowork new [<thư-mục>] [-m "<mô tả>"] [--remote [<url-git>]]` — không `<thư-mục>` ⇒ thư mục đang đứng; chưa có ⇒ tạo. **Tên dự án = tên thư mục**, đặt ở đâu cũng được.

| Thư mục | `kowork new` |
|---|---|
| Chưa có / trống | `git init`, khung `.kowork/`, bật ký, commit đầu |
| Có file, chưa là repo git | Như trên nhưng **chỉ commit khung**; file có sẵn để nguyên, chưa add (như `git init`); `.gitignore`/`.claude/CLAUDE.md` có sẵn chỉ được thêm dòng |
| Repo git chưa có kowork | Áp kowork, giữ lịch sử (dưới) |
| Đã là dự án kowork | Không tạo lại: đặt cho máy + kiểm (như gõ `kowork`); có `--remote` mà chưa có origin ⇒ thêm remote + push |
| Nằm trong một repo git khác | Dừng |

**Remote:**
- **Không `--remote`** ⇒ dự án chỉ ở máy. Thêm sau: đứng trong dự án `kowork new --remote <url-git>`.
- `--remote` không URL ⇒ `<--git-url của máy>/<tên>.git` (máy chưa khai ⇒ dừng, nhắc ghi URL).
- Kiểm **trước khi tạo gì**: ssh vào được; GitHub + `--git-token-file` ⇒ tạo repo **private** (có sẵn + private ⇒ dùng; công khai ⇒ dừng). Rồi xem remote:

| Remote | Kết quả |
|---|---|
| Rỗng | Push |
| Chưa có repo (máy chủ không tự tạo) | Dự án vẫn tạo ở máy; báo CHƯA push + lệnh push sau khi tạo repo rỗng, private |
| Có nội dung — là lịch sử của chính repo đang áp | Push tiếp |
| Có nội dung — khác lịch sử | Dừng, không push đè, không đổi gì |
| Có nội dung — thư mục mới | Dừng, không tạo gì; là dự án kowork ⇒ chỉ `git clone <url> <thư-mục> && cd <thư-mục> && kowork`; repo thường ⇒ `… && kowork new` (hỏi chủ repo) |
| Repo đã có `origin` khác URL | Dừng (đổi origin là việc của user) |

Push xong ⇒ **bảo vệ `main`** (cấm force-push + xoá): GitHub + token ⇒ tự bật ruleset `bao-ve-main` (gói miễn phí không hỗ trợ repo private ⇒ báo bỏ qua); máy chủ khác ⇒ in nhắc tự bật.

## Áp kowork cho repo có sẵn
Đứng ở gốc repo, `kowork new [-m "<mô tả>"]` ⇒ thêm khung, **không đổi nội dung**:
- Thêm `.kowork/` (5 file), `.hermes.md`; `.gitignore` / `.gitattributes` chỉ **thêm** dòng còn thiếu; `.claude/CLAUDE.md` có sẵn ⇒ thêm dòng import lên đầu. Đặt hook + tên commit, commit `[ME] áp kowork`, push nếu có remote.
- Trước khi áp: quét bí mật trong **mọi** file đang có (repo cũ có thể đã chứa sẵn) — thấy ⇒ dừng, không ghi gì.
- Dừng, không ghi gì khi: đã có `.kowork/`, còn `.cowork/`, có thay đổi chưa commit, không ở nhánh `main`, đã có `.hermes.md` riêng.

## Tham gia dự án có sẵn
`kowork join <url-git>` — clone vào thư mục dự án, đặt hook + tên commit (+ khoá ssh), kiểm có `.kowork/`.
- Chỉ cần quyền pull/push **repo đó** (khoá ssh của tài khoản được mời, deploy key…) — không token, không quyền tạo repo. Khoá riêng: `--git-key <khoá>` kèm `--git-url <tiền-tố của máy chủ/nhóm chứa repo>` (để kowork biết dùng khoá cho máy chủ nào), hoặc `Host` trong `~/.ssh/config`.
- Mỗi máy giữ **ngữ cảnh riêng** của mình; chuyện chung của dự án theo `.kowork/AGENTS.md` (chủ dự án, thành viên, quy ước) — RULES "Nhiều người, nhiều ngữ cảnh".
- Dự án đã bật ký ⇒ lệnh in **dòng khoá** của máy: gửi chủ dự án, chờ `kowork signers add` rồi mới commit.
- **Đã clone sẵn — ở bất cứ đâu** (`git clone` thường, thư mục nào cũng được): `cd` vào clone, gõ **`kowork`** ⇒ tự đặt hook, tên commit, ký, ghi vào danh sách dự án của máy (`~/.config/kowork/repos`), in dòng khoá nếu chưa được thêm, rồi kiểm. Máy chưa cài kowork ⇒ chạy `install` **ngay trong clone** là đặt luôn. Không cần `join`. Commit làm trên clone cũ mà **chưa push**: ký lại trước khi push — `git rebase --exec 'git commit --amend --no-edit -S' @{u}` (sau khi được thêm khoá). Commit đã push khi chưa cài ⇒ bị báo, user `--da-xem`.
- **Commit cũ** (trước mốc bật ký) **không bị kiểm**. Commit làm trên bản cũ rồi gộp vào **sau** mốc (pull rebase hay merge) **vẫn bị kiểm** — không ký ⇒ bị báo.
- Vào xong: đọc `.kowork/AGENTS.md`, thêm mình vào "Người trong dự án", commit + push.


## Kiểm dự án — `kowork check [<dự-án>]`
Đứng trong dự án gõ **`kowork`** (máy chưa đặt cho dự án ⇒ đặt trước, rồi kiểm) hoặc **`kowork check`** (chỉ kiểm); ở chỗ khác: `kowork check <đường-dẫn>`. Không phải dự án kowork ⇒ báo vậy; chưa bật ký ⇒ báo chưa kiểm được; đã bật ⇒ `fetch` rồi kiểm **mọi commit** từ mốc bật ký (cả commit trên máy chủ chưa kéo về): sạch ⇒ `OK` + số commit theo từng máy; có commit không đến từ máy đã cài kowork (không ký · khoá lạ · mạo tên) ⇒ LỖI kèm mã · ngày · tác giả · tiêu đề · lý do và lệnh xử lý. Mã thoát 0 = sạch. Không ghi gì.
`kowork audit [<dự-án>]` = như `check` + thiết lập của dự án trên máy này (hook, tên commit, ký, cách ly) + xử lý (`--huy` / `--da-xem`).

## Đọc STATE mới nhất — `kowork state [<dự-án>]`
In STATE + 3 mục cuối LOG **từ máy chủ** (`git fetch` + `git show origin/main:…`), không đổi cây làm việc, không cần pull. Dùng giữa phiên khi nghi bản đang đọc đã cũ (bên kia vừa đẩy việc). Không fetch được ⇒ đọc bản đang có, báo CHÚ Ý.

## Kiểm máy — `kowork doctor`
Cấu hình, công cụ, bản `~/.kowork` (sạch, hook), khoá ký, ngữ cảnh, truy cập máy chủ git, các repo cowork trên máy (hook, tên commit, ký, cách ly), tự thử hook chặn bí mật + kiểm chữ ký. Không ghi gì (`install` mới đặt). `kowork update` chạy `doctor`, đứng trong dự án thì chạy thêm `check`.

## Ký commit — phát hiện người chưa cài kowork / làm giả
- **Khoá:** `install` tạo khoá ký riêng của máy `~/.config/kowork/signing_key` (600) và đặt ký tự động cho mọi dự án (`commit.gpgsign`). Không cần làm gì thêm khi commit.
- **Danh sách:** `.kowork/allowed_signers` trong dự án. `kowork new` tạo sẵn; dự án cũ: chủ dự án `kowork signers init`. Thành viên mới: `kowork join` in **dòng khoá** ⇒ gửi chủ dự án ⇒ chủ dự án `kowork signers add "<dòng>"` (bỏ: `remove <tác-nhân@máy>`). Xem: `kowork signers`. Đăng ký tên + email của máy: `kowork signers name`.
- **Không làm giả được:** mỗi commit kiểm theo bản danh sách do commit **hợp lệ** ghi ⇒ người lạ tự thêm khoá: cả commit thêm lẫn mọi commit ký bằng khoá đó đều bị bắt. Ký bằng khoá của A mà đứng tên B ⇒ bắt (mạo tên).
- **Kiểm lúc nào:** commit (không có khoá ⇒ chặn) · `pre-push` (commit không ký hợp lệ ⇒ **chặn** push) · `post-merge`/`post-rewrite` sau pull (commit người khác ⇒ **cảnh báo + cách ly**: commit mới bị chặn tới khi user xử lý) · `kowork`/`kowork audit` (cả lịch sử) · **GitHub Actions** (repo có remote GitHub: `.github/workflows/kowork-ky.yml` kiểm sau mỗi push, có commit lạ ⇒ mở Issue — nhớ **Watch** repo để nhận thư).
- **Xử lý (user quyết):** `kowork audit --huy <mã>` = `git revert` + ghi `.kowork/da-xem` + LOG, commit, push · `kowork audit --da-xem <mã> "<lý do>"` = chấp nhận. Lịch sử giữ nguyên (không `--force`); commit có bí mật ⇒ **đổi bí mật** trước.
- **Giới hạn:** máy chủ không chặn được push (trừ khi máy chủ có hook riêng); khoá ký không mật khẩu (tác nhân tự commit) ⇒ ai chiếm được máy thì ký được; commit trước mốc bật ký không kiểm.

## Khi có commit từ máy chưa cài kowork — xử lý thế nào
**Nhận ra qua:** `kowork check` báo LỖI · CẢNH BÁO ngay sau `git pull` (repo bị **cách ly**: commit mới bị chặn) · Issue "kowork: commit không ký hợp lệ" trên GitHub · `pre-push` từ chối (commit của chính máy mình chưa ký).
1. **Dừng việc trong dự án đó, báo user** — mã · tác giả · tiêu đề · lý do (dòng LỖI). Tác nhân không tự quyết.
2. **Xem commit làm gì:** `git show --stat <mã>` (đọc nội dung, không in giá trị bí mật). Tác giả là ai — người trong "Người trong dự án", user tự sửa trên web, hay người lạ?
3. **Có bí mật?** (`kowork check`/cảnh báo ghi "trông giống bí mật") ⇒ **đổi bí mật đó trước tiên**: commit đã nằm trong lịch sử, huỷ không xoá được.
4. **User quyết một trong hai** (tác nhân chạy lệnh theo lời user):
   - **Đúng, giữ lại** (thành viên quên cài kowork / chưa được thêm khoá, user sửa trên web…) ⇒ `kowork audit --da-xem <mã> "<lý do>"`.
   - **Sai / lạ** ⇒ `kowork audit --huy <mã>` = `git revert` (lịch sử giữ nguyên). Revert xung đột ⇒ lệnh bỏ, sửa tay rồi `--da-xem`.
   Mỗi lệnh ghi `.kowork/da-xem` + mục LOG, commit, push. Xử lý hết ⇒ máy này hết cách ly; máy khác `git pull` là tự hết.
5. **Chặn tái diễn:**
   - Thành viên chưa cài ⇒ họ cài kowork (`git clone <url-kowork> ~/.kowork && ~/.kowork/kowork install --agent <tác-nhân>@<máy>`), chạy `kowork signers` trong dự án, gửi **dòng khoá** cho chủ dự án ⇒ chủ dự án `kowork signers add "<dòng>"`.
   - Người lạ / không nên có quyền ⇒ user **thu hồi quyền ghi** repo trên máy chủ git (thành viên, deploy key, token) — kowork không làm thay.
6. **Kiểm lại:** `kowork check` ⇒ OK; trên GitHub đóng Issue.
**Không bao giờ:** `--force` / viết lại lịch sử để xoá commit, tự thêm khoá của người khác khi user chưa đồng ý, `--no-verify`.

## Gỡ khỏi máy
`kowork uninstall` — **chỉ liệt kê** những gì sẽ gỡ, rồi nhắc gõ `kowork uninstall --yes` để gỡ thật.
- Gỡ: thiết lập kowork trong các repo ở thư mục dự án (`core.hooksPath`, `user.name`/`user.email`/`author.name`/`committer.*` do kowork đặt, `core.sshCommand` của khoá khai báo); liên kết skill trỏ vào `~/.kowork`; lệnh `~/.local/bin/kowork`; `~/.config/kowork/config`; `~/.kowork`.
- **Giữ**: nội dung dự án (`.kowork/`, lịch sử git), ngữ cảnh `~/.config/kowork/CONTEXT.md` và khoá ký `~/.config/kowork/signing_key` — thêm `--all` để xoá cả hai (cài lại ⇒ khoá mới, chủ dự án phải thêm lại).
- `~/.kowork` có sửa chưa commit / commit chưa push ⇒ dừng, không gỡ gì.
## Sửa luật
**Repo này chỉ để tải về dùng — không sửa trực tiếp.** Nguồn nằm trong dự án bàn luật `brain-cowork` (thư mục `san-pham/kowork/`), phát hành sang đây bằng `git subtree push`; sửa thẳng ở đây thì lần phát hành sau bị từ chối.
Đổi khung (tên file/thư mục kowork quy định) không bao giờ đổi tên nội dung riêng của dự án — xem RULES "Khung và nội dung".
Sửa ở nguồn ⇒ thêm một dòng vào "Thay đổi gần đây" đầu `_cowork-core/RULES.md` (`kowork update` in dòng đó ra cho mọi máy). Không đưa môi trường riêng (tên máy, IP, tài khoản) vào `_cowork-core/` — chỗ của nó là file ngữ cảnh.

## Tác nhân mới
1. **Quyền vào git** nơi đặt kowork/dự án: khoá SSH do user gắn vào tài khoản trên máy chủ git (khai bằng `--git-key`, hoặc `Host` trong `~/.ssh/config`). Lần đầu vào máy chủ: so fingerprint host key với trang chính thức của máy chủ trước khi `yes`.
2. **Cài đặt** (trên) → `kowork doctor` 0 lỗi.
3. **Đọc** `~/.config/kowork/CONTEXT.md`, `~/.kowork/_cowork-core/RULES.md`.
4. **File khởi động chung của mình** — thêm một dòng (Claude `~/.claude/CLAUDE.md`, Hermes `SOUL.md`, Codex `~/.codex/AGENTS.md`…):
   > Làm việc với user: đọc `~/.config/kowork/CONTEXT.md`. Dự án có `.kowork/` ⇒ đọc `.kowork/AGENTS.md` và theo `~/.kowork/_cowork-core/RULES.md`.
5. **Skill** (nếu có): đăng ký `~/.kowork/_cowork-core/skills/` (Claude: symlink từng skill vào `~/.claude/skills/`).
6. Báo user kết quả `kowork doctor` + tóm tắt 6 điều (RULES).
