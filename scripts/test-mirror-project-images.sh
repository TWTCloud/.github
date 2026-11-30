#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
export MIRROR_FIXTURE="$work"
digest=sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
export MIRROR_DIGEST="$digest"
export DISPLAY_DIGEST=sha256:03e70df671437010ed79a1c6867fdcaabeacc658ec145db4bc0842c7f0459480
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
      ghcr.io/twtcloud/display-control-preview:dev-v26.48.1) printf '%s\n' "$DISPLAY_DIGEST" ;;
      ghcr.io/twtcloud/display-control-preview:sha-407a648)
        if [[ -e "$MIRROR_FIXTURE/display-source-changed" ]]; then
          printf '%s\n' "$MIRROR_DIGEST"
        else
          printf '%s\n' "$DISPLAY_DIGEST"
        fi
        ;;
      docker.io/twtcloud/display-control:*)
        if [[ -f "$MIRROR_FIXTURE/${3##*:}" ]]; then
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
    case "$target" in
      ghcr.io/twtcloud/caddy-cloudflare:*)
        [[ "$source" == "ghcr.io/williamboglietti/caddy-cloudflare@$MIRROR_DIGEST" ]]
        expected="$MIRROR_DIGEST"
        ;;
      docker.io/twtcloud/display-control:dev-v26.48.1|docker.io/twtcloud/display-control:sha-407a648)
        [[ "$source" == "ghcr.io/twtcloud/display-control-preview@$DISPLAY_DIGEST" ]]
        [[ "$3 $4" == '--digest-tags=false --referrers=false' ]]
        expected="$DISPLAY_DIGEST"
        ;;
      *) exit 2 ;;
    esac
    printf '%s\n' "$expected" > "$MIRROR_FIXTURE/${target##*:}"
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

bash "$root/scripts/mirror-project-images.sh" display-control ghcr false
bash "$root/scripts/mirror-project-images.sh" display-control dockerhub true
test "$(wc -l < "$work/copied" | tr -d ' ')" = 2

touch "$work/display-source-changed"
if bash "$root/scripts/mirror-project-images.sh" display-control dockerhub false; then
  echo 'A changed Display Control source tag should block both copies.' >&2
  exit 1
fi
test "$(wc -l < "$work/copied" | tr -d ' ')" = 2
rm "$work/display-source-changed"

bash "$root/scripts/mirror-project-images.sh" display-control dockerhub false
test "$(cat "$work/dev-v26.48.1")" = "$DISPLAY_DIGEST"
test "$(cat "$work/sha-407a648")" = "$DISPLAY_DIGEST"
test "$(wc -l < "$work/copied" | tr -d ' ')" = 4
