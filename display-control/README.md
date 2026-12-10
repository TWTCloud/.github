# Display Control

[Public source repository](https://github.com/TWTCloud/Display-Control).

[Version française](https://github.com/TWTCloud/.github/blob/main/display-control/README.fr.md)

Display Control gives operators a web controller for managing Linux kiosks and digital signage. The controller manages screens and their content. An agent on each display host runs the kiosk player and reports its status.

## Get the beta

The public beta is available for **Linux on x86-64** (`linux/amd64`). The same image contains the controller and the display agent. Set `DISPLAY_ROLE` to `server` for the controller or `client` for the display agent.

```sh
docker pull ghcr.io/twtcloud/display-control:beta
```

Use `v0.8.3-beta1` to select this edition explicitly. The release page records its manifest digest for pinned deployments.

```sh
docker pull ghcr.io/twtcloud/display-control:v0.8.3-beta1
```

## Source code and licenses

The Display Control application is licensed under **AGPL-3.0-only**. Bundled third-party components keep their respective licenses. Download the corresponding application sources, third-party notices, Debian sources, and SHA-256 checksums from the [release for `v0.8.3-beta1`](https://github.com/TWTCloud/.github/releases/tag/display-control-v0.8.3-beta.1). [Earlier release sources](https://github.com/TWTCloud/.github/releases/tag/display-control-dev-v26.48.1)

[GitHub Container Registry](https://github.com/orgs/TWTCloud/packages/container/package/display-control) · [Contact TWT Cloud](https://www.twtcloud.com/en/)
