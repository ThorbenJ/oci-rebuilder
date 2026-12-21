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
PROJECT_REF=v2026.12.21a
PROJECT_PLATFORMS="linux/amd64 linux/arm64"
PROJECT_TIMEOUT_MINUTES=30
PROJECT_LATEST=true
PROJECT_BASE=quay.io/samba.org/samba-server:default-fedora-any@sha256:2a3b46dc558611927865c8ae01abc9e2b73f5eaba7be7e5437be9b3e2b9e90dd
PROJECT_OVERLAY_URL_TEMPLATE="https://github.com/ThorbenJ/smb-vfs-davix/releases/download/${PROJECT_REF}/vfs-davix-linux-__PAIR__.tar.gz"
PROJECT_OVERLAY_SHA256_AMD64=7988dc517f9689a527f904f3271fd16445810f94acdf569f11fae1ca3b91da07
PROJECT_OVERLAY_SHA256_ARM64=6d208fe5cc9f7e9fcd9193fad52f44670a769cc3f1246f7ef8256c23becf1619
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
| `samba-davix` | overlay | `quay.io/samba.org/samba-server:default-fedora-any` `@sha256:2a3b46dc…` + [smb-vfs-davix](https://github.com/ThorbenJ/smb-vfs-davix) `v2026.12.21a` | `linux/amd64` `linux/arm64` | Samba in front of WebDAV (Nextcloud dialect + sidecar); SBINDIR helpers linked from libexec; sambacc at deploy. See [`images/samba-davix/README.md`](images/samba-davix/README.md) |
