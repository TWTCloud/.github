# TWT Cloud on GitHub

This repository contains the [public TWT Cloud organization profile](https://github.com/TWTCloud).

Read the profile in [English](profile/README.md) or [French](profile/README.fr.md).

## Beta tags

Versioned beta images for TWT Cloud projects use `vMAJOR.MINOR.PATCH-betaN`.
PXE Tools uses tags such as `v0.1.0-beta44` and Display Control uses
`v0.8.3-beta1`. A tag such as `v0.1.0-beta44-arm64` selects a single-architecture
image. When available, `beta` selects the current public beta.

## Display Control

Display Control pairs a web controller with agents for Linux kiosks and digital signage.
The public beta `v0.8.3-beta1` is available for `linux/amd64`.

[Beta guide](https://github.com/TWTCloud/.github/tree/main/display-control) · [Beta release and corresponding sources](https://github.com/TWTCloud/.github/releases/tag/display-control-v0.8.3-beta.1) · [Earlier release sources](https://github.com/TWTCloud/.github/releases/tag/display-control-dev-v26.48.1)

## Container image mirrors

The [manual registry workflow](https://github.com/TWTCloud/.github/actions/workflows/mirror-public-images.yml)
copies existing Caddy Cloudflare, Proxmox Datacenter Manager, and PXE Tools release
tags to the `twtcloud` namespace. It preserves platform manifests and checks
the digest at the destination. Existing tags with a different digest require
inspection before a copy can proceed.

Select a registry and run the dry run to see the tags and digests. A GitHub
Container Registry run uses the workflow token. A Docker Hub run needs a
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
