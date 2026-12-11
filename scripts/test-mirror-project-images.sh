#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
export MIRROR_FIXTURE="$work"
digest=sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
export MIRROR_DIGEST="$digest"
export DISPLAY_DIGEST=sha256:4dde7cdd37cc76518b577ab37caf56d677bd9575e6ddf8496b60ae1a63b4c917
cat > "$work/regctl" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
case "$1 $2" in
  'tag ls')
    case "$3" in
      ghcr.io/williamboglietti/caddy-cloudflare)
        printf '%s\n' '2.11.9' 'latest' 'candidate-123-amd64'
        if [[ -e "$MIRROR_FIXTURE/caddy-prefixed-conflict" ]]; then
          printf '%s\n' 'v2.11.9'
        fi
        ;;
      docker.io/williamboglietti/caddy-cloudflare)
        printf '%s\n' '2.11.9' '2.11' '2' 'latest' 'candidate-123-amd64'
        ;;
      docker.io/williamboglietti/proxmox-datacenter-manager)
        printf '%s\n' '1.1.10' '1.1' 'latest' 'unreleased'
        ;;
      ghcr.io/twtcloud/pxe-tools)
        printf '%s\n' 'v0.1.0-beta44' 'v0.1.0-beta44-amd64' 'v0.1.0-beta44-arm64' \
          'v0.1.0-beta.44' '0.1.0-beta44'
        ;;
      *) exit 2 ;;
    esac
    ;;
  'manifest head')
    case "$3" in
      ghcr.io/williamboglietti/caddy-cloudflare:v2.11.9) printf 'sha256:%064d\n' 0 ;;
      ghcr.io/williamboglietti/caddy-cloudflare:*) printf '%s\n' "$MIRROR_DIGEST" ;;
      docker.io/williamboglietti/caddy-cloudflare:*|docker.io/williamboglietti/proxmox-datacenter-manager:*)
        printf '%s\n' "$MIRROR_DIGEST"
        ;;
      ghcr.io/twtcloud/pxe-tools:v0.1.0-beta44|ghcr.io/twtcloud/pxe-tools:v0.1.0-beta44-amd64|ghcr.io/twtcloud/pxe-tools:v0.1.0-beta44-arm64)
        printf '%s\n' "$MIRROR_DIGEST"
        ;;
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
      ghcr.io/twtcloud/display-control:v0.8.3-beta1) printf '%s\n' "$DISPLAY_DIGEST" ;;
      ghcr.io/twtcloud/display-control:beta)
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
      docker.io/twtcloud/display-control:v0.8.3-beta1|docker.io/twtcloud/display-control:beta)
        [[ "$source" == "ghcr.io/twtcloud/display-control@$DISPLAY_DIGEST" ]]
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
test "$(wc -l < "$work/copied" | tr -d ' ')" = 3
test -s "$work/latest"
test -s "$work/2.11.9"
test "$(cat "$work/v2.11.9")" = "$MIRROR_DIGEST"
test ! -e "$work/candidate-123-amd64"
touch "$work/conflict"
if bash "$root/scripts/mirror-project-images.sh" caddy-cloudflare ghcr false; then
  echo 'A conflicting tag should block the mirror.' >&2
  exit 1
fi
test "$(wc -l < "$work/copied" | tr -d ' ')" = 3

touch "$work/caddy-prefixed-conflict"
if bash "$root/scripts/mirror-project-images.sh" caddy-cloudflare ghcr true; then
  echo 'Conflicting Caddy source tags should block alias creation.' >&2
  exit 1
fi

pxe_output=$(bash "$root/scripts/mirror-project-images.sh" pxe-tools ghcr true)
for tag in v0.1.0-beta44 v0.1.0-beta44-amd64 v0.1.0-beta44-arm64; do
  grep -Fq "ghcr.io/twtcloud/pxe-tools:$tag ->" <<< "$pxe_output"
done
test "$(wc -l <<< "$pxe_output" | tr -d ' ')" = 3

caddy_output=$(bash "$root/scripts/mirror-project-images.sh" caddy-cloudflare dockerhub true)
for tag in 2.11.9 v2.11.9 2.11 2 latest; do
  grep -Fq " -> docker.io/twtcloud/caddy-cloudflare:$tag (" <<< "$caddy_output"
done
grep -Fq 'docker.io/williamboglietti/caddy-cloudflare:2.11.9 ->' <<< "$caddy_output"
test "$(wc -l <<< "$caddy_output" | tr -d ' ')" = 5

pdm_output=$(bash "$root/scripts/mirror-project-images.sh" proxmox-datacenter-manager dockerhub true)
for tag in 1.1.10 1.1 latest; do
  grep -Fq "docker.io/williamboglietti/proxmox-datacenter-manager:$tag -> docker.io/twtcloud/proxmox-datacenter-manager:$tag (" <<< "$pdm_output"
done
test "$(wc -l <<< "$pdm_output" | tr -d ' ')" = 3

bash "$root/scripts/mirror-project-images.sh" display-control ghcr false
bash "$root/scripts/mirror-project-images.sh" display-control dockerhub true
test "$(wc -l < "$work/copied" | tr -d ' ')" = 3

touch "$work/display-source-changed"
if bash "$root/scripts/mirror-project-images.sh" display-control dockerhub false; then
  echo 'A changed Display Control source tag should block both copies.' >&2
  exit 1
fi
test "$(wc -l < "$work/copied" | tr -d ' ')" = 3
rm "$work/display-source-changed"

bash "$root/scripts/mirror-project-images.sh" display-control dockerhub false
test "$(cat "$work/v0.8.3-beta1")" = "$DISPLAY_DIGEST"
test "$(cat "$work/beta")" = "$DISPLAY_DIGEST"
test "$(wc -l < "$work/copied" | tr -d ' ')" = 5
