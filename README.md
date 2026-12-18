# oci-rebuilder

Rebuild or overlay container images for the platforms you need and push them to GHCR.

There is no `push` or schedule trigger. Edit the catalog, push the git remote yourself, then run **Rebuild** from the Actions tab.

The catalog has two recipes:

- **rebuild** — clone an upstream git ref and build its Dockerfile (kanidm-admin).
- **overlay** — `FROM` a digest-pinned base image, drop a release tarball on it, push the result (samba-davix).

`PROJECT_KIND` defaults to `rebuild`. Overlay images do not accept the workflow **ref** override; bump pins in `images/<name>.sh` instead.

## Add a rebuild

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

## Add an overlay

Drop `images/<name>.sh` plus `images/<name>/Containerfile`. The URL template must contain `__PAIR__` (`amd64` or `arm64`):

```bash
PROJECT_NAME=samba-davix
PROJECT_KIND=overlay
PROJECT_REF=v2026.12.18a
PROJECT_PLATFORMS="linux/amd64 linux/arm64"
PROJECT_TIMEOUT_MINUTES=30
PROJECT_LATEST=true
PROJECT_BASE=quay.io/samba.org/samba-server:default-fedora-any@sha256:130246d8aaa455c1267491fa7aa643cbc00dc2c6d0f84269cb15fee4e7305216
PROJECT_OVERLAY_URL_TEMPLATE="https://github.com/ThorbenJ/smb-vfs-davix/releases/download/${PROJECT_REF}/vfs-davix-linux-__PAIR__.tar.gz"
PROJECT_OVERLAY_SHA256_AMD64=8e0b25be7903182ed11da7e0818dd5ca77ce86e5dd187e88e6de18dd06ab012c
PROJECT_OVERLAY_SHA256_ARM64=dc60947f822e2fd382aedd33bf09645b727f10b29ca7b0d2d3595c18d80f6719
```

Bump an overlay by editing `PROJECT_REF` and both sha256s, and `PROJECT_BASE` when the base digest moves. Then Actions → **Rebuild** → image name.

`PROJECT_PLATFORMS` is a space-separated list (`linux/arm64`, `linux/amd64`). Each platform builds on a native GitHub-hosted runner (`ubuntu-24.04-arm` / `ubuntu-24.04`). The published name is `ghcr.io/<github-owner>/$PROJECT_NAME:$PROJECT_REF`.

Then: push, Actions → **Rebuild** → Run workflow. Leave **image** empty to rebuild every `images/*.sh`, or set it to a `PROJECT_NAME`.

## GHCR

The first push creates a private package even on a public repo. Set the package **public** if a cluster should pull it without a pull secret.

A public GitHub repo is required for free ARM minutes.

The catalog repo is MIT. Overlay runtime images inherit the base image plus overlay tarball licenses (samba-davix: samba-server, vfs_davix, davix+).

## Catalog

| Image | Kind | Upstream / base | Platforms | Notes |
|---|---|---|---|---|
| `kanidm-admin` | rebuild | [zyrakq/kanidm-admin](https://github.com/zyrakq/kanidm-admin) `v1.0.1` | `linux/arm64` | customization features; no testcontainer crates |
| `samba-davix` | overlay | `quay.io/samba.org/samba-server:default-fedora-any` `@sha256:130246d8…` + [smb-vfs-davix](https://github.com/ThorbenJ/smb-vfs-davix) `v2026.12.18a` | `linux/amd64` `linux/arm64` | `davix.so` on Fedora 45 / Samba 4.25.3; sambacc config at deploy time |
