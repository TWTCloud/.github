#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 3 || ( "$3" != true && "$3" != false ) ]]; then
  echo 'Usage: mirror-project-images.sh PROJECT {ghcr|dockerhub} {true|false}' >&2
  exit 2
fi

project="$1"
registry="$2"
dry_run="$3"
pinned_digest=''
copy_flags=(--digest-tags --referrers)

case "$project" in
  caddy-cloudflare|proxmox-datacenter-manager)
    source="ghcr.io/williamboglietti/$project"
    release_tag='^(latest|v?[0-9]+(\.[0-9]+){0,2})$'
    ;;
  pxe-tools)
    source="ghcr.io/twtcloud/$project"
    release_tag='^v[0-9]+\.[0-9]+\.[0-9]+(-beta[0-9]+)?(-amd64|-arm64)?$'
    ;;
  display-control)
    source='ghcr.io/twtcloud/display-control-preview'
    pinned_digest='sha256:03e70df671437010ed79a1c6867fdcaabeacc658ec145db4bc0842c7f0459480'
    source_tags=$'dev-v26.48.1\nsha-407a648'
    release_tag='^(dev-v26\.48\.1|sha-407a648)$'
    copy_flags=(--digest-tags=false --referrers=false)
    ;;
  *) echo "Unknown project: $project" >&2; exit 2 ;;
esac

case "$project:$registry" in
  display-control:ghcr) destination="$source" ;;
  *:ghcr) destination="ghcr.io/twtcloud/$project" ;;
  *:dockerhub) destination="docker.io/twtcloud/$project" ;;
  *) echo "Unknown registry: $registry" >&2; exit 2 ;;
esac

if [[ -z "$pinned_digest" ]]; then
  source_tags="$(regctl tag ls "$source")"
fi
tags=()
digests=()

while IFS= read -r tag; do
  [[ "$tag" =~ $release_tag ]] || continue
  digest="$(regctl manifest head "$source:$tag")"
  if [[ ! "$digest" =~ ^sha256:[0-9a-f]{64}$ ]]; then
    echo "Unexpected manifest digest for $source:$tag" >&2
    exit 1
  fi
  if [[ -n "$pinned_digest" && "$digest" != "$pinned_digest" ]]; then
    echo "Source tag differs from the reviewed digest: $source:$tag" >&2
    exit 1
  fi
  tags+=("$tag")
  digests+=("$digest")
done <<< "$source_tags"

if (( ${#tags[@]} == 0 )); then
  echo "No release tags found in $source" >&2
  exit 1
fi

for i in "${!tags[@]}"; do
  target="$destination:${tags[$i]}"
  digest="${digests[$i]}"
  printf '%s:%s -> %s (%s)\n' "$source" "${tags[$i]}" "$target" "$digest"
  [[ "$dry_run" == false && "$source" != "$destination" ]] || continue

  if current="$(regctl manifest head "$target" 2>&1)"; then
    if [[ "$current" != "$digest" ]]; then
      echo "Destination tag already points to a different digest: $target" >&2
      exit 1
    fi
  elif ! grep -Eiq '(^|[^[:digit:]])404([^[:digit:]]|$)|manifest unknown|name unknown|not found' <<< "$current"; then
    printf '%s\n' "$current" >&2
    exit 1
  fi
done

if [[ "$dry_run" == true || "$source" == "$destination" ]]; then
  exit 0
fi

for i in "${!tags[@]}"; do
  target="$destination:${tags[$i]}"
  digest="${digests[$i]}"
  regctl image copy "${copy_flags[@]}" "$source@$digest" "$target"
  actual="$(regctl manifest head "$target")"
  if [[ "$actual" != "$digest" ]]; then
    echo "Digest mismatch after copying $target" >&2
    exit 1
  fi
  printf 'Verified %s at %s\n' "$target" "$digest"
done
