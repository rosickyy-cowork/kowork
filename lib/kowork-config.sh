# kowork-config.sh — cấu hình máy cho kowork (đọc bởi lệnh `kowork`). Không chứa giá trị riêng của ai.
# File: ${KOWORK_CONFIG_FILE:-~/.config/kowork/config}, dạng KHOA=giá-trị (đọc từng dòng, KHÔNG source).
# Ưu tiên: tham số dòng lệnh > biến môi trường > file > mặc định.
#   KOWORK_AGENT          <tác-nhân>@<máy> — tên commit (bắt buộc)
#   KOWORK_NAME           tên hiện trên commit (author)     — mặc định trống = KOWORK_AGENT. Committer luôn là KOWORK_AGENT (chữ ký so theo tên đó)
#   KOWORK_EMAIL          email commit                      — mặc định <KOWORK_AGENT>.local
#   KOWORK_PROJECTS       thư mục chứa dự án                — mặc định ~/projects
#   KOWORK_GIT_URL        tiền tố nơi lưu dự án mới, hoặc "local". Vd: git@github.com:org · git@gitlab.com:nhom
#                         · ssh://git@host:2222/org · file:///srv/git   (dự án x ⇒ <tiền-tố>/x.git) — mặc định trống
#   KOWORK_GIT_HOST       tên Host trong ~/.ssh/config dùng THAY máy chủ của KOWORK_GIT_URL (vd github-bot) — chỉ dùng
#                         khi máy này có Host đó; không có ⇒ dùng máy chủ trong URL (+ KOWORK_GIT_KEY) — mặc định trống
#   KOWORK_GIT_USER       tài khoản mong đợi khi ssh vào máy chủ git (lời chào); "*" = ai cũng được — mặc định trống
#   KOWORK_GIT_KEY        khoá SSH riêng ⇒ đặt core.sshCommand, không cần ~/.ssh/config — mặc định trống (khoá mặc định của ssh)
#   KOWORK_GIT_TOKEN_FILE file token để tự tạo repo (hiện hỗ trợ máy chủ GitHub) — mặc định trống
KOWORK_KEYS="KOWORK_AGENT KOWORK_NAME KOWORK_EMAIL KOWORK_PROJECTS KOWORK_GIT_URL KOWORK_GIT_HOST KOWORK_GIT_USER KOWORK_GIT_KEY KOWORK_GIT_TOKEN_FILE"
KOWORK_CONFIG_FILE="${KOWORK_CONFIG_FILE:-${XDG_CONFIG_HOME:-$HOME/.config}/kowork/config}"
KOWORK_CTX="$HOME/.config/kowork/CONTEXT.md"   # ngữ cảnh của máy — FILE THẬT, đường CỐ ĐỊNH (CLAUDE.md của mọi dự án import); kowork install --context chép vào
KOWORK_REPOS="$HOME/.config/kowork/repos"         # danh sách dự án kowork của máy (đường dẫn thật, mỗi dòng một) — ở đâu cũng được
KOWORK_SIGN_KEY="$HOME/.config/kowork/signing_key"   # khoá KÝ COMMIT riêng của máy (ed25519, quyền 600) — install tạo; KHÔNG dùng để ssh
KOWORK_HOME="${KOWORK_HOME:-$HOME/.kowork}"      # chỗ cài CỐ ĐỊNH; dự án + hook trỏ vào $KOWORK_HOME/_cowork-core

cowork_load_config() {
  local k v n src="$KOWORK_CONFIG_FILE" line
  local -A raw=()
  declare -gA KOWORK_SRC=()
  for k in $KOWORK_KEYS; do [ -n "${!k:-}" ] && KOWORK_SRC[$k]="môi trường"; done
  if [ -r "$src" ]; then
    while IFS= read -r line; do
      [[ "$line" =~ ^KOWORK_([A-Z_]+)=(.*)$ ]] || continue
      v="${BASH_REMATCH[2]}"; v="${v%\"}"; v="${v#\"}"; v="${v/#\~/$HOME}"; raw[${BASH_REMATCH[1]}]="$v"
    done < "$src"
  fi
  for k in $KOWORK_KEYS; do
    [ -n "${!k:-}" ] && continue; n="${k#KOWORK_}"
    [ -n "${raw[$n]:-}" ] && { printf -v "$k" '%s' "${raw[$n]}"; KOWORK_SRC[$k]=file; }
  done
  [ -n "${KOWORK_PROJECTS:-}" ] || { KOWORK_PROJECTS="$HOME/projects"; KOWORK_SRC[KOWORK_PROJECTS]="mặc định"; }
  if [ -n "${KOWORK_AGENT:-}" ] && [ -z "${KOWORK_EMAIL:-}" ]; then KOWORK_EMAIL="$KOWORK_AGENT.local"; KOWORK_SRC[KOWORK_EMAIL]="mặc định"; fi
  for k in KOWORK_AGENT KOWORK_NAME KOWORK_EMAIL KOWORK_GIT_URL KOWORK_GIT_HOST KOWORK_GIT_USER KOWORK_GIT_KEY KOWORK_GIT_TOKEN_FILE; do printf -v "$k" '%s' "${!k:-}"; done
  KOWORK_PROJECTS="${KOWORK_PROJECTS%/}"; KOWORK_GIT_URL="${KOWORK_GIT_URL%/}"
}

# Hướng dẫn đặt tên tác nhân ($1 = câu mở đầu).
agent_help() {
  local f="${KOWORK_CONFIG_FILE/#$HOME/\~}"
  echo "$1 — tên dạng <tác-nhân>@<máy>, chữ thường + số + gạch (vd claude@macmini, codex@laptop)."
  echo "  Đặt bằng lệnh:  kowork config --agent <tác-nhân>@<máy>"
  echo "  Hoặc sửa file $f — thêm/sửa dòng:  KOWORK_AGENT=<tác-nhân>@<máy>   rồi chạy: kowork install"
  echo "  (Đặt xong: đứng trong dự án gõ kowork để đặt cho dự án đó.)"
}
# Kiểm giá trị; in lỗi, trả 1 nếu sai.
cowork_validate() {
  local e=0
  if [ -z "${KOWORK_AGENT:-}" ]; then agent_help "Chưa có tên tác nhân"; e=1
  elif ! [[ "$KOWORK_AGENT" =~ ^[a-z0-9-]+@[a-z0-9-]+$ ]]; then agent_help "Tên tác nhân sai dạng: '$KOWORK_AGENT'"; e=1; fi
  [[ "$KOWORK_NAME" == *[\<\>]* ]] && { echo "KOWORK_NAME sai: '$KOWORK_NAME' (không có dấu < >)"; e=1; }
  [ -z "$KOWORK_EMAIL" ] || [[ "$KOWORK_EMAIL" =~ ^[^[:space:]\<\>@]+@[^[:space:]\<\>]+$ ]] || { echo "KOWORK_EMAIL sai: '$KOWORK_EMAIL' (vd ten@mien.com)"; e=1; }
  case "$KOWORK_GIT_URL" in ""|local|*://*|*@*:*|/*) ;; *) echo "KOWORK_GIT_URL sai: $KOWORK_GIT_URL (vd git@gitlab.com:nhom · ssh://git@host:2222/org · local)"; e=1 ;; esac
  return $e
}

# Nội dung file cấu hình từ giá trị đang dùng (bỏ khoá trống và email mặc định; $HOME ⇒ ~).
cowork_config_text() {
  local k v
  printf '# kowork — cấu hình máy này (kowork install ghi). Không chứa bí mật.\n'
  for k in $KOWORK_KEYS; do
    [ $k = KOWORK_EMAIL ] && [ "$KOWORK_EMAIL" = "$KOWORK_AGENT.local" ] && continue
    v="${!k}"; [ -z "$v" ] && continue
    [[ "$v" == "$HOME"* ]] && v="~${v#"$HOME"}"; printf '%s=%s\n' "$k" "$v"
  done
}

# ---------- git/ssh dùng chung ----------
# URL git ⇒ "<user@host> <port>" nếu là ssh (scp-like hoặc ssh://); trống nếu file://, đường dẫn, https…
git_ssh_target() {
  local u="$1"
  if [[ "$u" =~ ^ssh://([^@/]+@)?([^:/]+)(:([0-9]+))?/ ]]; then echo "${BASH_REMATCH[1]}${BASH_REMATCH[2]} ${BASH_REMATCH[4]:-22}"
  elif [[ "$u" =~ ^([^@/:]+@)?([^:/]+):[^/] ]] && [[ "$u" != *://* ]]; then echo "${BASH_REMATCH[1]}${BASH_REMATCH[2]} 22"; fi
}
# Phần đường dẫn của URL (sau host): git@h:org/x.git ⇒ org/x.git
git_url_path() {
  local u="$1"
  if [[ "$u" =~ ^ssh://[^/]+/(.*)$ ]]; then echo "${BASH_REMATCH[1]}"
  elif [[ "$u" != *://* ]] && [[ "$u" =~ ^([^@/:]+@)?[^:/]+:(.*)$ ]]; then echo "${BASH_REMATCH[-1]}"; fi
}
# Tên máy thật sau ~/.ssh/config (alias ⇒ HostName); "host" ở dạng user@host.
git_real_host() { ssh -G "${1#*@}" 2>/dev/null | awk '/^hostname /{print $2; exit}'; }
# Tài khoản trong lời chào ssh -T của máy chủ git (GitHub · GitLab · Gitea/Forgejo); trống nếu không nhận ra.
git_greeting_user() {
  sed -nE 's/^Hi there, ([^!]+)!.*/\1/p; s/^Welcome to GitLab, @([^!]+)!.*/\1/p; s/^Hi ([^!]+)! You.*/\1/p' <<< "$1" | head -1
}
# Máy chủ (không user, không cổng) của URL ssh.
git_url_host() { local t; t="$(git_ssh_target "$1")"; t="${t% *}"; echo "${t#*@}"; }
# KOWORK_GIT_HOST có phải tên đặt trong cấu hình ssh không. Hỏi chính ssh (ssh -G) nên hiểu cả Include, Match, Host có mẫu *:
# có Host + HostName ⇒ ra tên máy khác; không có ⇒ ssh trả lại đúng tên đã hỏi (chữ thường).
git_alias_ok() {
  [ -n "${KOWORK_GIT_HOST:-}" ] || return 1
  local real; real="$(git_real_host "$KOWORK_GIT_HOST")"
  [ -n "$real" ] && [ "$real" != "${KOWORK_GIT_HOST,,}" ]
}
# URL thật sẽ dùng: cùng máy chủ với KOWORK_GIT_URL + có Host KOWORK_GIT_HOST ⇒ thay máy chủ bằng Host đó.
git_effective_url() {
  local u="$1"
  git_alias_ok && [ -n "$(git_url_host "$u")" ] && [ "$(git_url_host "$u")" = "$(git_url_host "$KOWORK_GIT_URL")" ] || { echo "$u"; return; }
  if [[ "$u" =~ ^ssh://([^@/]+@)?[^:/]+(:[0-9]+)?/(.*)$ ]]; then echo "ssh://${BASH_REMATCH[1]}$KOWORK_GIT_HOST${BASH_REMATCH[2]}/${BASH_REMATCH[3]}"
  elif [[ "$u" =~ ^([^@/:]+@)?[^:/]+:(.*)$ ]]; then echo "${BASH_REMATCH[1]}$KOWORK_GIT_HOST:${BASH_REMATCH[2]}"
  else echo "$u"; fi
}
# Khoá khai báo (KOWORK_GIT_KEY) dùng cho URL này? — cùng máy chủ VÀ cùng nhóm/org (tiền tố đường dẫn) với KOWORK_GIT_URL.
#   Vd KOWORK_GIT_URL=git@github.com:org-a ⇒ git@github.com:org-a/x.git dùng khoá; git@github.com:org-b/y.git thì KHÔNG (khoá mặc định).
git_key_applies() {
  [ -n "${KOWORK_GIT_KEY:-}" ] && [ -n "$(git_url_host "$1")" ] && [ "$(git_url_host "$1")" = "$(git_url_host "$KOWORK_GIT_URL")" ] || return 1
  local base; base="$(git_url_path "$KOWORK_GIT_URL")"; base="${base%/}"
  [ -z "$base" ] || [[ "$(git_url_path "$1")" == "$base"/* ]]
}
# Lệnh ssh cho một URL: không hỏi, có hạn chờ; khoá khai báo chỉ khi git_key_applies.
git_ssh_cmd_for() {
  local k=""
  git_key_applies "$1" && k=" -i $KOWORK_GIT_KEY -o IdentitiesOnly=yes"
  printf 'ssh -o BatchMode=yes -o ConnectTimeout=8%s' "$k"
}
# git trong một repo, dùng core.sshCommand của repo (nếu có) + không hỏi.
git_q() { local r="$1" sc; shift; sc="$(git -C "$r" config core.sshCommand 2>/dev/null)"; GIT_SSH_COMMAND="${sc:-ssh} -o BatchMode=yes -o ConnectTimeout=8" git -C "$r" "$@"; }
# ssh -T tới máy chủ của URL; in lời chào (máy chủ git thường trả mã khác 0 nên không dựa vào mã).
git_greeting() { local t p; read -r t p <<< "$(git_ssh_target "$1")"; [ -n "$t" ] || return 1; $(git_ssh_cmd_for "$1") -T -p "$p" "$t" 2>&1 </dev/null; }
