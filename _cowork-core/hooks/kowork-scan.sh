#!/bin/bash
# kowork-scan.sh — bộ quét dùng chung cho các hook kowork (pre-commit, post-merge, post-rewrite). Không phải hook.
# Chỉ in tên file / commit / số dòng — KHÔNG in nội dung (tránh lộ bí mật ra log).

# Đường dẫn không bao giờ được vào git ⇒ in lý do (trống nếu ổn)
kw_path_reason() {
  # file giữ chỗ / file mẫu: không chặn theo TÊN (nội dung vẫn bị quét như mọi file)
  case "${1##*/}" in .gitkeep|.keep|.env.example|.env.sample|.env.template|.env.dist) return 0 ;; esac
  case "$1" in
    .kowork/private/*)                  echo "file nhạy cảm (.kowork/private/)" ;;
    .env|.env.*|*/.env|*/.env.*)        echo "file .env" ;;
    secrets/*|*/secrets/*)              echo "thư mục secrets/" ;;
    *.key|*.pem|*.p12|*.pfx|*.kdbx)     echo "file khoá/chứng chỉ" ;;
    *id_rsa*|*id_ed25519*|*id_ecdsa*)   echo "khoá SSH" ;;
  esac
}

# Nội dung trông giống bí mật
KW_PAT='-----BEGIN [A-Z ]*PRIVATE KEY-----'
KW_PAT+='|gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}'
KW_PAT+='|sk-(ant-)?[A-Za-z0-9_-]{30,}|xox[abpr]-[A-Za-z0-9-]{20,}|AKIA[0-9A-Z]{16}'
KW_PAT+='|discord(app)?\.com/api/webhooks/[0-9]+/[A-Za-z0-9_-]{20,}'
KW_PAT+='|[0-9]{8,10}:[A-Za-z0-9_-]{35}'
KW_PAT+='|(password|passwd|pwd|secret|token|api[_-]?key)[[:space:]]*[=:][[:space:]]*["'"'"']?[A-Za-z0-9_+/=-]{16,}'
kw_skip() { case "$1" in hooks/*) return 0 ;; esac; return 1; }

# Quét các commit VỪA KÉO VỀ ($1 = khoảng git, vd A..B). Không chặn được (đã vào lịch sử) — chỉ CẢNH BÁO to.
kw_scan_incoming() {
  local range="$1" c n=0 warn="" f r out sub au ky=0
  [ -n "$(git rev-list -1 HEAD -- "$KW_SIGNERS" 2>/dev/null)" ] && ky=1   # dự án đã bật ký ⇒ tên commit do kw_verify_range lo
  for c in $(git rev-list --no-merges "$range" 2>/dev/null); do
    n=$((n+1)); sub="$(git log -1 --format=%s "$c")"; au="$(git log -1 --format=%cn "$c")"   # committer = tên tác nhân; author là tên hiện, đặt tuỳ ý (kowork config --name)
    [ "$ky" = 1 ] || { [[ "$sub" =~ ^\[[a-z0-9-]+@[a-z0-9-]+\] ]] && [[ "$au" =~ ^[a-z0-9-]+@[a-z0-9-]+$ ]]; } \
      || warn+="  - ${c:0:7} (người commit '$au'): không theo dạng [tác-nhân@máy] — người push có thể CHƯA cài kowork (không có hook chặn bí mật)"$'\n'
    while IFS= read -r f; do
      [ -z "$f" ] && continue
      r="$(kw_path_reason "$f")"; [ -n "$r" ] && warn+="  - ${c:0:7}: $r: $f"$'\n'
    done < <(git diff-tree --no-commit-id --name-only -r --diff-filter=ACMR "$c")
    out="$(git diff-tree --no-commit-id -p -r "$c" \
      | awk '/^\+\+\+ /{f=substr($0,7); next} /^\+/{print f "\t" substr($0,2)}' \
      | grep -Ei -- "$KW_PAT" | cut -f1 | grep -v '^hooks/' | sort | uniq -c | awk '{print $2" ("$1" dòng)"}')"
    while IFS= read -r f; do [ -n "$f" ] && warn+="  - ${c:0:7}: trông giống bí mật: $f"$'\n'; done <<< "$out"
  done
  [ -z "$warn" ] && return 0
  {
    echo "=================== kowork CẢNH BÁO — commit vừa kéo về ($n commit) ==================="
    printf '%s' "$warn"
    echo "  Đã nằm trong lịch sử git (không chặn được). Báo user NGAY: bí mật ⇒ đổi bí mật đó; người push chưa cài kowork ⇒ nhắc cài."
    echo "  Không --force / viết lại lịch sử (RULES §4). Xem lại: git log --stat $range"
    echo "========================================================================================="
  } >&2
  return 1
}

# ================= Ký commit =================
# Mỗi máy có khoá ký riêng (~/.config/kowork/signing_key); mọi commit trong dự án tự ký (commit.gpgsign).
# Danh sách chữ ký hợp lệ: .kowork/allowed_signers (dạng của git), mỗi dòng một khoá:
#   <tác-nhân@máy> namespaces="git" <khoá công khai>
#   <tên> namespaces="git" <khoá công khai> <tác-nhân@máy> <<email>>     máy đã đăng ký tên + email (kowork signers name)
# Cột đầu = tên người commit (committer) phải đứng; có <email> ⇒ email người commit cũng phải khớp.
# Mỗi commit được kiểm với danh sách ở COMMIT CHA (danh sách đã được tin) ⇒ người lạ không tự thêm mình được.
# Mốc = commit đầu tiên thêm danh sách: commit trước mốc không kiểm; chính mốc kiểm theo danh sách của nó.
# Commit đã được user xử lý (huỷ bằng revert / chấp nhận) ghi ở .kowork/da-xem ⇒ không báo lại.
KW_SIGNERS=.kowork/allowed_signers
KW_DAXEM=.kowork/da-xem

# Người commit mà khoá của máy này phải đứng ở repo hiện tại ⇒ "<tên>|<email>" (email trống = không đòi): lấy từ dòng chứa
# khoá trong danh sách ở HEAD (chưa có ở HEAD ⇒ file đang có). Khoá chưa có trong danh sách ⇒ $1 (đăng ký ở máy).
# Khoá: KW_KEY (đường file, lệnh kowork truyền vào) hoặc user.signingkey của repo.
kw_committer() {
  local key l; key="$(cut -d' ' -f2 "${KW_KEY:-$(git config user.signingkey)}.pub" 2>/dev/null)"
  l="$(git show "HEAD:$KW_SIGNERS" 2>/dev/null || cat "$(git rev-parse --show-toplevel)/$KW_SIGNERS" 2>/dev/null)"
  l="$([ -n "$key" ] && awk -v k="$key" '!/^#/ && $4 == k { e = match($0, /<[^<>]+>$/) ? substr($0, RSTART + 1, RLENGTH - 2) : ""; print $1 "|" e; exit }' <<< "$l")"
  printf '%s' "${l:-${1:-}}"
}
# Đặt committer.name / committer.email của clone này theo danh sách (gọi sau khi kéo về / commit đổi danh sách).
# user.name luôn là tên tác nhân; user.email theo cấu hình máy.
kw_sync_committer() {
  local me ten em; me="$(git config --local user.name)"; [[ "$me" =~ ^[a-z0-9-]+@[a-z0-9-]+$ ]] || return 0
  IFS='|' read -r ten em <<< "$(kw_committer "${1:-}")"; [ -n "$ten" ] || return 0
  [ "$ten" = "$me" ] && ten=""
  _kw_dat committer.name "$ten"; _kw_dat committer.email "$em"
}
_kw_dat() {   # $1 khoá cấu hình · $2 giá trị (trống ⇒ bỏ)
  local cur; cur="$(git config --local "$1")"; [ "$cur" = "$2" ] && return 0
  if [ -n "$2" ]; then git config --local "$1" "$2"; else git config --local --unset "$1"; fi
}

# kw_verify_range <tip> <đối số rev-list…> — in "<mã-đủ>\t<lý do>" cho mỗi commit KHÔNG hợp lệ; trả 1 nếu có.
#   <tip>: commit lấy mốc + danh sách đã xem (thường HEAD / commit sắp push). Trả 2 nếu thiếu ssh-keygen.
# Danh sách dùng để kiểm commit C = bản ở commit gần nhất (trước C) đã SỬA danh sách và commit đó HỢP LỆ
#   (hoặc user chấp nhận) ⇒ người lạ tự thêm khoá: commit thêm bị bắt VÀ mọi commit ký bằng khoá đó sau này cũng bị bắt.
kw_verify_range() {
  local tip="$1"; shift
  command -v ssh-keygen >/dev/null || { printf 'thiếu ssh-keygen — không kiểm được chữ ký\n' >&2; return 2; }
  local moc; moc="$(git rev-list --reverse "$tip" -- "$KW_SIGNERS" 2>/dev/null | head -1)"
  [ -n "$moc" ] || return 0                                   # chưa bật ký
  git cat-file -e "$moc:$KW_SIGNERS" 2>/dev/null || return 0
  _kw_tmp="$(mktemp -d)"; _kw_moc="$moc"
  declare -gA _kw_truoc=() _kw_xem=() _kw_ok=()
  local c x; while read -r c; do _kw_truoc[$c]=1; done < <(git rev-list "$moc^@" 2>/dev/null)   # commit trước mốc
  while IFS= read -r x; do [[ "$x" =~ ^([0-9a-f]{40}).*(HUỶ|CHẤP) ]] && _kw_xem[${BASH_REMATCH[1]}]="${BASH_REMATCH[2]}"; done < <(git show "$tip:$KW_DAXEM" 2>/dev/null)
  local bad=0 why
  for c in $(git rev-list "$@" 2>/dev/null); do
    [ -n "${_kw_truoc[$c]:-}" ] && continue
    [ -n "${_kw_xem[$c]:-}" ] && continue
    _kw_why "$c"; why="$_KW_R"; [ -z "$why" ] && continue
    printf '%s\t%s\n' "$c" "$why"; bad=1
  done
  rm -rf "$_kw_tmp"; return $bad
}
# danh sách ký được tin để kiểm commit $1 ⇒ _KW_F (đường file tạm; trống nếu không tìm được)
_kw_list_for() {
  local c="$1" m blob f
  if [ "$c" = "$_kw_moc" ]; then m="$c"
  else
    m="$(git rev-list -1 "$c^" -- "$KW_SIGNERS")"
    while [ -n "$m" ] && [ "$m" != "$_kw_moc" ]; do
      if git cat-file -e "$m:$KW_SIGNERS" 2>/dev/null; then
        [ "${_kw_xem[$m]:-}" = CHẤP ] && break
        if [ "${_kw_xem[$m]:-}" != HUỶ ]; then _kw_why "$m"; [ -z "$_KW_R" ] && break; fi
      fi
      m="$(git rev-list -1 "$m^" -- "$KW_SIGNERS")"          # commit sửa danh sách không đáng tin / đã xoá ⇒ lùi về bản trước
    done
    [ -n "$m" ] || m="$_kw_moc"   # commit làm trên bản CŨ (trước khi bật ký) rồi gộp vào sau ⇒ kiểm theo danh sách ở mốc
  fi
  _KW_F=""; [ -n "$m" ] && blob="$(git rev-parse -q --verify "$m:$KW_SIGNERS" 2>/dev/null)" || return 0
  f="$_kw_tmp/$blob"; [ -f "$f" ] || git cat-file blob "$blob" > "$f"; _KW_F="$f"
}
# lý do commit $1 không hợp lệ ⇒ _KW_R (trống = hợp lệ); nhớ kết quả
_kw_why() {
  local c="$1" f st sg cn ce em r
  if [ -n "${_kw_ok[$c]+x}" ]; then _KW_R="${_kw_ok[$c]}"; return; fi
  _kw_list_for "$c"; f="$_KW_F"
  if [ -z "$f" ]; then r="không tìm được danh sách ký đáng tin trước commit này"
  else
    IFS='|' read -r st sg cn ce < <(git -c gpg.ssh.allowedSignersFile="$f" log -1 --format='%G?|%GS|%cn|%ce' "$c" 2>/dev/null)
    case "$st" in
      G) em="$(awk -v p="$sg" '$1 == p && match($0, /<[^<>]+>$/) { print substr($0, RSTART + 1, RLENGTH - 2); exit }' "$f")"
         if [ "$sg" != "$cn" ]; then r="ký bằng khoá của $sg nhưng commit đứng tên $cn (mạo tên)"
         elif [ -n "$em" ] && [ "${em,,}" != "${ce,,}" ]; then r="email người commit là $ce, khác email đã đăng ký $em"
         else r=""; fi ;;
      N) r="KHÔNG có chữ ký — người commit chưa cài kowork / sửa trên web / tắt ký" ;;
      B) r="chữ ký HỎNG — commit bị sửa sau khi ký" ;;
      *) r="khoá ký KHÔNG có trong danh sách đáng tin ($KW_SIGNERS) — người lạ, hoặc thành viên chưa được chủ dự án thêm khoá" ;;
    esac
  fi
  _kw_ok[$c]="$r"; _KW_R="$r"
}
# In danh sách lỗi của kw_verify_range cho người đọc (mã ngắn · ngày · tác giả · tiêu đề · lý do).
kw_print_bad() {
  local c why; while IFS=$'\t' read -r c why; do
    [ -n "$c" ] || continue
    printf '  - %s %s (%s) "%s"\n      ⇒ %s\n' "${c:0:7}" "$(git log -1 --format='%cs' "$c")" "$(git log -1 --format='%an' "$c")" "$(git log -1 --format='%s' "$c" | cut -c1-70)" "$why"
  done
}
# Repo đang bị CÁCH LY? (có commit lạ chưa xử lý). In mã chưa xử lý; trả 0 nếu đang cách ly.
#   $1: nguồn danh sách đã xem: "index" (đang commit) hoặc một ref (mặc định HEAD).
kw_quarantine() {
  local cl; cl="$(git rev-parse --git-dir 2>/dev/null)/kowork-cach-ly"; [ -s "$cl" ] || return 1
  local daxem c con=""
  if [ "${1:-HEAD}" = index ]; then daxem="$(git show ":$KW_DAXEM" 2>/dev/null)"; else daxem="$(git show "${1:-HEAD}:$KW_DAXEM" 2>/dev/null)"; fi
  while read -r c; do [ -n "$c" ] && ! grep -q "^$c" <<< "$daxem" && con+="$c"$'\n'; done < <(cut -f1 "$cl" | sort -u)
  [ -n "$con" ] || { rm -f "$cl"; return 1; }             # mọi commit trong cờ đã được xử lý ⇒ gỡ cờ
  printf '%s' "$con"; return 0
}
# Sau khi kéo về: kiểm chữ ký các commit mới; có lỗi ⇒ CẢNH BÁO to + ghi cờ CÁCH LY (pre-commit chặn tới khi user xử lý).
kw_check_incoming() {
  local tip="$1" range="$2" out cl
  out="$(kw_verify_range "$tip" "$range")"; [ -z "$out" ] && return 0
  cl="$(git rev-parse --git-dir)/kowork-cach-ly"; printf '%s\n' "$out" >> "$cl"
  {
    echo "=================== kowork CẢNH BÁO — commit lạ (chữ ký không hợp lệ) ==================="
    kw_print_bad <<< "$out"
    echo "  Đã nằm trong lịch sử git. Repo này bị CÁCH LY: commit mới bị chặn cho tới khi user xử lý."
    echo "  Báo user NGAY. Xem: kowork audit · user quyết: kowork audit --huy <mã> (git revert) | --da-xem <mã> \"<lý do>\""
    echo "  Không --force / viết lại lịch sử (RULES §4)."
    echo "========================================================================================="
  } >&2
  return 1
}
