# oci-rebuilder

Rebuild upstream container images for the platforms you need and push them to GHCR.

There is no `push` or schedule trigger. Edit the catalog, push the git remote yourself, then run **Rebuild** from the Actions tab.

## Add an image

Drop `images/<name>.sh` and sourceable vars:

```bash
PROJECT_NAME=kanidm-admin
PROJECT_GIT=https://github.com/zyrakq/kanidm-admin.git
PROJECT_REF=v1.0.1
PROJECT_DOCKER=Dockerfile
PROJECT_CONTEXT=.
PROJECT_PLATFORMS="linux/arm64"
PROJECT_TIMEOUT_MINUTES=120
PROJECT_LATEST=true
PROJECT_BUILD_ARGS="CARGO_BUILD_FLAGS=--no-default-features --features customization"
```

`PROJECT_PLATFORMS` is a space-separated list (`linux/arm64`, `linux/amd64`). Each platform builds on a native GitHub-hosted runner (`ubuntu-24.04-arm` / `ubuntu-24.04`). The published name is `ghcr.io/<github-owner>/$PROJECT_NAME:$PROJECT_REF`.

Then: push, Actions → **Rebuild** → Run workflow. Leave **image** empty to rebuild every `images/*.sh`, or set it to a `PROJECT_NAME`.

## GHCR

The first push creates a private package even on a public repo. Set the package **public** if a cluster should pull it without a pull secret.

A public GitHub repo is required for free ARM minutes.

## Catalog

| Image | Upstream | Platforms | Notes |
|---|---|---|---|
| `kanidm-admin` | [zyrakq/kanidm-admin](https://github.com/zyrakq/kanidm-admin) `v1.0.1` | `linux/arm64` | customization features; no testcontainer crates |

ABK still points at `ghcr.io/zyrakq/kanidm-admin` until that pin is retargeted.
