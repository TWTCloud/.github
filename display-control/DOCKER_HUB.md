# Display Control on Docker Hub

| Setting | Value |
| --- | --- |
| Repository | `twtcloud/display-control` |
| Visibility | Public |
| Description | Web controller and Linux kiosk agent for digital signage. |
| Category | Content management system |

Apply the overview below after the workflow publishes and verifies both tags.

---

# Display Control

Display Control pairs a web controller with agents for Linux kiosks and digital signage. Use the controller to manage screens and their content. The agent runs the kiosk player and reports its status.

## Download the beta

The public beta is available for **Linux on x86-64** (`linux/amd64`). Set `DISPLAY_ROLE=server` for the controller or `DISPLAY_ROLE=client` for the agent.

```sh
docker pull twtcloud/display-control:beta
```

| Tag | Purpose |
| --- | --- |
| `beta` | Current public beta. |
| `0.8.3-beta.1` | This edition of the beta. |

The release page records the manifest digest for pinned deployments.

## Source code and licenses

The application is licensed under **AGPL-3.0-only**. The release links to the corresponding application source, Debian source archives, third-party notices and SHA-256 checksums. [Download the sources](https://github.com/TWTCloud/.github/releases/tag/display-control-v0.8.3-beta.1)

[GitHub Container Registry](https://github.com/orgs/TWTCloud/packages/container/package/display-control-preview) · [Documentation en français](https://github.com/TWTCloud/.github/blob/main/display-control/README.fr.md) · [Contact TWT Cloud](https://www.twtcloud.com/en/)
