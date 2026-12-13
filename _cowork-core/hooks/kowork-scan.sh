#!/bin/bash
# kowork-scan.sh — bộ quét dùng chung cho các hook kowork (pre-commit, post-merge, post-rewrite). Không phải hook.
# Chỉ in tên file / commit / số dòng — KHÔNG in nội dung (tránh lộ bí mật ra log).

# Đường dẫn không bao giờ được vào git ⇒ in lý do (trống nếu ổn)
kw_path_reason() {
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
  local range="$1" c n=0 warn="" f r out sub au
  for c in $(git rev-list --no-merges "$range" 2>/dev/null); do
    n=$((n+1)); sub="$(git log -1 --format=%s "$c")"; au="$(git log -1 --format=%an "$c")"
    [[ "$sub" =~ ^\[[a-z0-9-]+@[a-z0-9-]+\] ]] && [[ "$au" =~ ^[a-z0-9-]+@[a-z0-9-]+$ ]] \
      || warn+="  - ${c:0:7} (tác giả '$au'): không theo dạng [tác-nhân@máy] — người push có thể CHƯA cài kowork (không có hook chặn bí mật)"$'\n'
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
