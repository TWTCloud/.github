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

## Download the development preview

`dev-v26.48.1` is a development preview for **Linux on x86-64** (`linux/amd64`). Set `DISPLAY_ROLE=server` for the controller or `DISPLAY_ROLE=client` for the agent.

```sh
docker pull twtcloud/display-control:dev-v26.48.1
```

| Tag | Purpose |
| --- | --- |
| `dev-v26.48.1` | Named development preview. |
| `sha-407a648` | The same build identified by its application revision. |

For a pinned deployment, use `twtcloud/display-control@sha256:03e70df671437010ed79a1c6867fdcaabeacc658ec145db4bc0842c7f0459480`.

## Source code and licenses

The application is licensed under **AGPL-3.0-only**. The release includes the corresponding application source, Debian source archives, third-party notices and SHA-256 checksums. [Download the sources](https://github.com/TWTCloud/.github/releases/tag/display-control-dev-v26.48.1)

[GitHub Container Registry](https://github.com/orgs/TWTCloud/packages/container/package/display-control-preview) · [Documentation en français](https://github.com/TWTCloud/.github/blob/main/display-control/README.fr.md) · [Contact TWT Cloud](https://www.twtcloud.com/en/)
