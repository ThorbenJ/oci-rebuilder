# oci-rebuilder

Rebuild or overlay container images for the platforms you need and push them to GHCR.

There is no `push` or schedule trigger. Edit the catalog, push the git remote yourself, then run **Rebuild** from the Actions tab.

The catalog has two recipes:

- **rebuild** — clone an upstream git ref and build its Dockerfile (kanidm-admin, vaultwarden). Optional `images/<name>/*.patch` are `git apply`'d after clone, in lexical order; a hunk mismatch fails the job. Pin `PROJECT_REF` and refresh patches on tag bumps.
- **overlay** — `FROM` a digest-pinned base image, drop a release tarball on it (and optional extra bins such as kubectl), push the result (samba-davix). Overlay images are not patched.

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

Optional `images/<name>/*.patch` (unified diffs from the upstream tree) are applied after clone. A mismatch fails the job; bump `PROJECT_REF` and the patches together.

## Add an overlay

Drop `images/<name>.sh` plus `images/<name>/Containerfile`. The URL template must contain `__PAIR__` (`amd64` or `arm64`):

```bash
PROJECT_NAME=samba-davix
PROJECT_KIND=overlay
PROJECT_REF=v2026.12.21b
PROJECT_PLATFORMS="linux/amd64 linux/arm64"
PROJECT_TIMEOUT_MINUTES=30
PROJECT_LATEST=true
PROJECT_BASE=quay.io/samba.org/samba-server:default-fedora-any@sha256:2a3b46dc558611927865c8ae01abc9e2b73f5eaba7be7e5437be9b3e2b9e90dd
PROJECT_OVERLAY_URL_TEMPLATE="https://github.com/ThorbenJ/smb-vfs-davix/releases/download/${PROJECT_REF}/vfs-davix-linux-__PAIR__.tar.gz"
PROJECT_OVERLAY_SHA256_AMD64=e3f9bf83c1d41110f28807375f7a12979e69ab43654466512384090966b943f4
PROJECT_OVERLAY_SHA256_ARM64=a97712ba63a462be27e1e1eb94dc7b57706638b16fcb32619c2b4f15f108f08f
PROJECT_KUBECTL_URL_TEMPLATE="https://dl.k8s.io/release/v1.37.3/bin/linux/__PAIR__/kubectl"
PROJECT_KUBECTL_SHA256_AMD64=9a1b55af2795b25dd288dbef62387db9b5530087ab918d28c6ad067f2e3cb07c
PROJECT_KUBECTL_SHA256_ARM64=da160b41491cc5c5e575d78bb665810fb900f70fad666d834094b24ec56d304f
```

Bump an overlay by editing `PROJECT_REF` and both tarball sha256s, kubectl pins when that binary moves, and `PROJECT_BASE` when the base digest moves. Then Actions → **Rebuild** → image name.

`PROJECT_PLATFORMS` is a space-separated list (`linux/arm64`, `linux/amd64`). Each platform builds on a native GitHub-hosted runner (`ubuntu-24.04-arm` / `ubuntu-24.04`). The published name is `ghcr.io/<github-owner>/$PROJECT_NAME:$PROJECT_REF`.

Then: push, Actions → **Rebuild** → Run workflow. Leave **image** empty to rebuild every `images/*.sh`, or set it to a `PROJECT_NAME`.

## GHCR

The first push creates a private package even on a public repo. Set the package **public** if a cluster should pull it without a pull secret.

A public GitHub repo is required for free ARM minutes.

The catalog repo is MIT. Overlay runtime images inherit the base image plus overlay tarball licenses (samba-davix: samba-server, vfs_davix, davix+, kubectl Apache-2.0). The vaultwarden image is AGPL-3.0-only.

## Catalog

| Image | Kind | Upstream / base | Platforms | Notes |
|---|---|---|---|---|
| `kanidm-admin` | rebuild | [zyrakq/kanidm-admin](https://github.com/zyrakq/kanidm-admin) `v1.0.1` | `linux/arm64` | customization features; no testcontainer crates |
| `vaultwarden` | rebuild | [dani-garcia/vaultwarden](https://github.com/dani-garcia/vaultwarden) `1.38.0` debian-slim | `linux/amd64` `linux/arm64` | `DB=sqlite,mysql,postgresql,s3`; AWS SDK credential chain patched out. See [`images/vaultwarden/README.md`](images/vaultwarden/README.md) |
| `samba-davix` | overlay | `quay.io/samba.org/samba-server:default-fedora-any` `@sha256:2a3b46dc…` + [smb-vfs-davix](https://github.com/ThorbenJ/smb-vfs-davix) `v2026.12.21b` + kubectl `v1.37.3` | `linux/amd64` `linux/arm64` | Samba in front of WebDAV (Nextcloud dialect + k8s sidecar); `/usr/bin/kubectl`; SBINDIR helpers linked from libexec; sambacc at deploy. See [`images/samba-davix/README.md`](images/samba-davix/README.md) |
