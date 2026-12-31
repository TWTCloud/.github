# TWT Cloud on GitHub

This repository contains the [public TWT Cloud organization profile](https://github.com/TWTCloud).

Read the profile in [English](profile/README.md) or [French](profile/README.fr.md).

## Public image tags

Use `vMAJOR.MINOR.PATCH` for a stable release and `vMAJOR.MINOR.PATCH-betaN`
for a beta. For example, `v2.11.9` selects a stable Caddy Cloudflare release
and `v0.1.0-beta44` selects a PXE Tools beta. Suffixes such as `-arm64` select
a single-architecture image when published. Channel tags such as `beta` and
`latest` can move between releases.

This is the target convention. The table shows what each public repository
actually published on **17 December 2026**. GHCR addresses start with
`ghcr.io/twtcloud/`, Docker Hub addresses with `docker.io/twtcloud/`. Image
tags are those of the newest published version; older versions and CI tags are
omitted. Numbers in the first column refer to the deviations below the table.

| Repository | Latest Git tag | GitHub release | Image tags | GHCR | Docker Hub |
| --- | --- | --- | --- | --- | --- |
| [caddy-cloudflare](https://github.com/TWTCloud/caddy-cloudflare) (1) | `v2.11.4`, plus `auto-caddy-*` build tags | None | `v2.11.9`, `2.11.9`, `2.11`, `2`, `latest` | Yes | Yes |
| [Proxmox-Datacenter-Manager](https://github.com/TWTCloud/Proxmox-Datacenter-Manager) (2) | `v1.1.10` | `v1.1.10` | `1.1.10`, `1.1`, `latest` | Yes | Yes |
| [status-page](https://github.com/TWTCloud/status-page) (2) | `v1.2.0` | `v1.2.0` | `1.2.0`, `1.2`, `1`, `latest`, `main` | Yes | Yes |
| [pxe-tools](https://github.com/TWTCloud/pxe-tools) (3) | `v0.1.0-beta69` | `v0.1.0-beta69` | `v0.1.0-beta59`, with `-amd64` and `-arm64` variants | Yes | **No** |
| [Display-Control](https://github.com/TWTCloud/Display-Control) (4) | `v0.8.3-beta1` | `v0.8.3-beta1` (pre-release) | `v0.8.3-beta1`, `0.8.3-beta.1`, `beta`, `dev`, `dev-v26.48.1` | Yes | **No** |
| [MyEasyToolkit](https://github.com/TWTCloud/MyEasyToolkit) (5) | `build-<commit>-<run>` | `build-<commit>-<run>` (pre-releases) | No image | – | – |
| [.github](https://github.com/TWTCloud/.github) (4) | `display-control-v0.8.3-beta.1` | `display-control-v0.8.3-beta.1` (pre-release, sources only) | No image | – | – |

Deviations from the convention:

1. Caddy Cloudflare images follow the upstream Caddy version. Each complete
   version has a `v` alias. Versions after `2.11.4` have no matching `v` Git tag,
   and the repository has no GitHub release.
2. Proxmox Datacenter Manager and status-page image tags have no `v` prefix,
   although their Git tags and releases do.
3. PXE Tools betas 60 to 69 have a release but no container image. Some earlier
   betas have none either. Releases from beta 56 onward are not marked as
   pre-releases on GitHub.
4. `0.8.3-beta.1` is an alias of the Display Control beta `v0.8.3-beta1`, with the
   same digest. The corresponding sources use the `-beta.N` spelling in their tag.
5. MyEasyToolkit has no `vMAJOR.MINOR.PATCH` tag.

To check a row, replace the repository and image names. No registry login is
needed. Docker Hub answers `404` when the repository does not exist.

```bash
gh release list --repo TWTCloud/pxe-tools --limit 100
gh api --paginate repos/TWTCloud/pxe-tools/tags --jq '.[].name'

image=twtcloud/pxe-tools
token=$(curl -fsS "https://ghcr.io/token?service=ghcr.io&scope=repository:${image}:pull" | jq -r .token)
curl -fsS -H "Authorization: Bearer $token" "https://ghcr.io/v2/$image/tags/list?n=1000" | jq -r '.tags[]'
curl -fsS "https://hub.docker.com/v2/repositories/$image/tags?page_size=100" | jq -r '.results[].name'
```

## TWT Cast

TWT Cast pairs a web controller with agents for Linux kiosks and digital signage.
The [current installation guide](https://github.com/TWTCloud/twt-cast/blob/main/docs/installation.en.md) covers the public beta for `linux/amd64`.

Display Control was the former name. Its [0.8.3 beta release and corresponding sources](https://github.com/TWTCloud/.github/releases/tag/display-control-v0.8.3-beta.1) and [earlier release sources](https://github.com/TWTCloud/.github/releases/tag/display-control-dev-v26.48.1) remain available. Existing operators can follow the [migration guide](https://github.com/TWTCloud/twt-cast/blob/main/docs/passage-twt-cast.md).

## Container image mirrors

The [manual registry workflow](https://github.com/TWTCloud/.github/actions/workflows/mirror-public-images.yml)
copies existing Caddy Cloudflare, Proxmox Datacenter Manager, and PXE Tools release
tags to the `twtcloud` namespace. It preserves platform manifests and checks
the digest at the destination. Existing tags with a different digest require
inspection before a copy can proceed.

The historical Docker Hub releases of Caddy Cloudflare and Proxmox Datacenter
Manager are now available under `twtcloud`. The migration preserved the release
digests and the per-platform manifests. The `candidate-*` tags used in Caddy CI
were excluded.

[Caddy Cloudflare on Docker Hub](https://hub.docker.com/r/twtcloud/caddy-cloudflare) · [Proxmox Datacenter Manager on Docker Hub](https://hub.docker.com/r/twtcloud/proxmox-datacenter-manager)

Select a registry and run the dry run to see the tags and digests and check
the destination anonymously. The dry run fails if a destination tag has a
different digest or the destination cannot be checked. A GitHub Container
Registry copy uses the workflow token. A Docker Hub copy needs a
repository secret named `DOCKERHUB_TWTCLOUD_TOKEN` with push rights to the three
public repositories. Set `DOCKERHUB_TWTCLOUD_USERNAME` if the token uses a login
other than `twtcloud`.

GitHub packages created by the workflow must be made public in package
settings. Each mirrored repository should be accessible with an anonymous
pull before its address is included in installation instructions.

### Display Control on Docker Hub

Select `display-control` and `dockerhub` in the workflow to verify or mirror the
tags `beta` and `v0.8.3-beta1`. The workflow checks both tags against the approved
digest and refuses to replace a destination tag with different contents.

Create `twtcloud/display-control` as a public Docker Hub repository and grant
an organization access token Image Push access to that repository. Store it as
the `DOCKERHUB_DISPLAY_CONTROL_TOKEN` Actions secret in this repository. Set
`DOCKERHUB_DISPLAY_CONTROL_USERNAME` when the token uses a login other than
`twtcloud`.

[Docker Hub overview and settings](display-control/DOCKER_HUB.md)
