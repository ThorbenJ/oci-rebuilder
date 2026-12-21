# samba-davix — overlay vfs_davix onto quay.io/samba.org/samba-server
# Runtime image for ABK; sambacc/smb.conf stay at deploy time.
PROJECT_NAME=samba-davix
PROJECT_KIND=overlay
PROJECT_REF=v2026.12.21b
PROJECT_PLATFORMS="linux/amd64 linux/arm64"
PROJECT_TIMEOUT_MINUTES=30
PROJECT_LATEST=true
# latest on this registry is fedora amd64 only. default-fedora-any is the F45 index (quay GC's old indexes).
PROJECT_BASE=quay.io/samba.org/samba-server:default-fedora-any@sha256:2a3b46dc558611927865c8ae01abc9e2b73f5eaba7be7e5437be9b3e2b9e90dd
PROJECT_OVERLAY_URL_TEMPLATE="https://github.com/ThorbenJ/smb-vfs-davix/releases/download/${PROJECT_REF}/vfs-davix-linux-__PAIR__.tar.gz"
PROJECT_OVERLAY_SHA256_AMD64=e3f9bf83c1d41110f28807375f7a12979e69ab43654466512384090966b943f4
PROJECT_OVERLAY_SHA256_ARM64=a97712ba63a462be27e1e1eb94dc7b57706638b16fcb32619c2b4f15f108f08f
PROJECT_KUBECTL_URL_TEMPLATE="https://dl.k8s.io/release/v1.37.3/bin/linux/__PAIR__/kubectl"
PROJECT_KUBECTL_SHA256_AMD64=9a1b55af2795b25dd288dbef62387db9b5530087ab918d28c6ad067f2e3cb07c
PROJECT_KUBECTL_SHA256_ARM64=da160b41491cc5c5e575d78bb665810fb900f70fad666d834094b24ec56d304f
