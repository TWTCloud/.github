# Display Control

[English version](https://github.com/TWTCloud/.github/tree/main/display-control)

Display Control permet de gérer des bornes Linux et des écrans d’affichage dynamique depuis un contrôleur web. Le contrôleur gère les écrans et leurs contenus. Un agent installé sur chaque machine d’affichage lance le lecteur de la borne et remonte son état.

## Télécharger la version de développement

`dev-v26.48.1` est une version de développement pour **Linux sur x86-64** (`linux/amd64`). La même image contient le contrôleur et l’agent d’affichage. Utilisez `DISPLAY_ROLE=server` pour le contrôleur ou `DISPLAY_ROLE=client` pour l’agent.

```sh
docker pull ghcr.io/twtcloud/display-control:dev-v26.48.1
```

Pour un déploiement reproductible, utilisez l’empreinte du manifeste publié.

```sh
docker pull ghcr.io/twtcloud/display-control@sha256:03e70df671437010ed79a1c6867fdcaabeacc658ec145db4bc0842c7f0459480
```

| Tag | Usage |
| --- | --- |
| `dev-v26.48.1` | Version de développement présentée sur cette page. |
| `sha-407a648` | Image de la révision `407a64835df4927cf4727b2180807a4fae1d2098`. |
| `dev` | Tag de développement évolutif. Utilisez l’empreinte pour figer un déploiement. |

## Code source et licences

L’application Display Control est distribuée sous licence **AGPL-3.0-only**. Les composants tiers conservent leurs licences respectives. Les sources de l’application, les notices tierces, les modalités d’accès aux sources et les sommes SHA-256 sont disponibles dans la [publication `dev-v26.48.1`](https://github.com/TWTCloud/.github/releases/tag/display-control-dev-v26.48.1).

[GitHub Container Registry](https://github.com/orgs/TWTCloud/packages/container/package/display-control) · [Contacter TWT Cloud](https://www.twtcloud.com/fr/)
