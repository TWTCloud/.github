#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
export MIRROR_FIXTURE="$work"
digest=sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
export MIRROR_DIGEST="$digest"
cat > "$work/regctl" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
case "$1 $2" in
  'tag ls')
    printf '%s\n' '2.11.9' 'latest' 'candidate-123-amd64'
    ;;
  'manifest head')
    case "$3" in
      ghcr.io/williamboglietti/caddy-cloudflare:*) printf '%s\n' "$MIRROR_DIGEST" ;;
      ghcr.io/twtcloud/caddy-cloudflare:*)
        if [[ -e "$MIRROR_FIXTURE/conflict" ]]; then
          printf 'sha256:%064d\n' 0
        elif [[ -f "$MIRROR_FIXTURE/${3##*:}" ]]; then
          cat "$MIRROR_FIXTURE/${3##*:}"
        else
          echo 'manifest unknown' >&2
          exit 1
        fi
        ;;
      *) exit 2 ;;
    esac
    ;;
  'image copy')
    source="${*: -2:1}"
    target="${*: -1}"
    [[ "$source" == "ghcr.io/williamboglietti/caddy-cloudflare@$MIRROR_DIGEST" ]]
    [[ "$target" == ghcr.io/twtcloud/caddy-cloudflare:* ]]
    printf '%s\n' "$MIRROR_DIGEST" > "$MIRROR_FIXTURE/${target##*:}"
    printf '%s\n' "$target" >> "$MIRROR_FIXTURE/copied"
    ;;
  *) exit 2 ;;
esac
MOCK
chmod +x "$work/regctl"
export PATH="$work:$PATH"

bash "$root/scripts/mirror-project-images.sh" caddy-cloudflare ghcr true
test ! -e "$work/copied"
bash "$root/scripts/mirror-project-images.sh" caddy-cloudflare ghcr false
test "$(wc -l < "$work/copied" | tr -d ' ')" = 2
test -s "$work/latest"
test -s "$work/2.11.9"
test ! -e "$work/candidate-123-amd64"
touch "$work/conflict"
if bash "$root/scripts/mirror-project-images.sh" caddy-cloudflare ghcr false; then
  echo 'A conflicting tag should block the mirror.' >&2
  exit 1
fi
test "$(wc -l < "$work/copied" | tr -d ' ')" = 2
