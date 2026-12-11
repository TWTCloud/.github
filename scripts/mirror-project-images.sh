#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 3 || ( "$3" != true && "$3" != false ) ]]; then
  echo 'Usage: mirror-project-images.sh PROJECT {ghcr|dockerhub} {true|false}' >&2
  exit 2
fi

project="$1"
registry="$2"
dry_run="$3"
version_tag='v[0-9]+\.[0-9]+\.[0-9]+'
pinned_digest=''
copy_flags=(--digest-tags --referrers)

case "$project" in
  caddy-cloudflare|proxmox-datacenter-manager)
    case "$registry" in
      ghcr) source="ghcr.io/williamboglietti/$project" ;;
      dockerhub) source="docker.io/williamboglietti/$project" ;;
      *) echo "Unknown registry: $registry" >&2; exit 2 ;;
    esac
    release_tag='^(latest|v?[0-9]+(\.[0-9]+){0,2})$'
    ;;
  pxe-tools)
    source="ghcr.io/twtcloud/$project"
    release_tag="^${version_tag}(-beta[0-9]+)?(-amd64|-arm64)?$"
    ;;
  display-control)
    source='ghcr.io/twtcloud/display-control'
    pinned_digest='sha256:4dde7cdd37cc76518b577ab37caf56d677bd9575e6ddf8496b60ae1a63b4c917'
    source_tags=$'v0.8.3-beta1\nbeta'
    release_tag="^(${version_tag}-beta[0-9]+|beta)$"
    copy_flags=(--digest-tags=false --referrers=false)
    ;;
  *) echo "Unknown project: $project" >&2; exit 2 ;;
esac

case "$project:$registry" in
  *:ghcr) destination="ghcr.io/twtcloud/$project" ;;
  *:dockerhub) destination="docker.io/twtcloud/$project" ;;
  *) echo "Unknown registry: $registry" >&2; exit 2 ;;
esac

if [[ -z "$pinned_digest" ]]; then
  source_tags="$(regctl tag ls "$source")"
fi
tags=()
source_names=()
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
  source_names+=("$tag")
  digests+=("$digest")
  if [[ "$project" == caddy-cloudflare && "$tag" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    versioned_tag="v$tag"
    if grep -Fxq "$versioned_tag" <<< "$source_tags"; then
      if [[ "$(regctl manifest head "$source:$versioned_tag")" != "$digest" ]]; then
        echo "Source tags $source:$tag and $source:$versioned_tag have different digests" >&2
        exit 1
      fi
    else
      tags+=("$versioned_tag")
      source_names+=("$tag")
      digests+=("$digest")
    fi
  fi
done <<< "$source_tags"

if (( ${#tags[@]} == 0 )); then
  echo "No release tags found in $source" >&2
  exit 1
fi

for i in "${!tags[@]}"; do
  target="$destination:${tags[$i]}"
  digest="${digests[$i]}"
  printf '%s:%s -> %s (%s)\n' "$source" "${source_names[$i]}" "$target" "$digest"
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
