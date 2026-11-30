# Display Control

[Version française](https://github.com/TWTCloud/.github/blob/main/display-control/README.fr.md)

Display Control gives operators a web controller for managing Linux kiosks and digital signage. The controller manages screens and their content. An agent on each display host runs the kiosk player and reports its status.

## Get the development preview

`dev-v26.48.1` is a development preview for **Linux on x86-64** (`linux/amd64`). The same image contains the controller and the display agent. Set `DISPLAY_ROLE` to `server` for the controller or `client` for the display agent.

```sh
docker pull ghcr.io/twtcloud/display-control:dev-v26.48.1
```

Pin to the published manifest digest for repeatable deployment.

```sh
docker pull ghcr.io/twtcloud/display-control@sha256:03e70df671437010ed79a1c6867fdcaabeacc658ec145db4bc0842c7f0459480
```

| Tag | Purpose |
| --- | --- |
| `dev-v26.48.1` | Named build of this development preview. |
| `sha-407a648` | Build for application revision `407a64835df4927cf4727b2180807a4fae1d2098`. |
| `dev` | Moving development tag. Use a manifest digest when pinning a deployment. |

## Source code and licenses

The Display Control application is licensed under **AGPL-3.0-only**. Bundled third-party components keep their respective licenses. Download the corresponding application sources, third-party notices, source availability information, and SHA-256 checksums from the [release for `dev-v26.48.1`](https://github.com/TWTCloud/.github/releases/tag/display-control-dev-v26.48.1).

[GitHub Container Registry](https://github.com/orgs/TWTCloud/packages/container/package/display-control) · [Contact TWT Cloud](https://www.twtcloud.com/en/)
