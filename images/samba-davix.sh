# samba-davix — overlay vfs_davix onto quay.io/samba.org/samba-server
# Runtime image for ABK; sambacc/smb.conf stay at deploy time.
PROJECT_NAME=samba-davix
PROJECT_KIND=overlay
PROJECT_REF=v2026.12.18a
PROJECT_PLATFORMS="linux/amd64 linux/arm64"
PROJECT_TIMEOUT_MINUTES=30
PROJECT_LATEST=true
# latest on this registry is fedora amd64 only. default-fedora-any is the F45/Samba 4.25.3 index.
PROJECT_BASE=quay.io/samba.org/samba-server:default-fedora-any@sha256:130246d8aaa455c1267491fa7aa643cbc00dc2c6d0f84269cb15fee4e7305216
PROJECT_OVERLAY_URL_TEMPLATE="https://github.com/ThorbenJ/smb-vfs-davix/releases/download/${PROJECT_REF}/vfs-davix-linux-__PAIR__.tar.gz"
PROJECT_OVERLAY_SHA256_AMD64=8e0b25be7903182ed11da7e0818dd5ca77ce86e5dd187e88e6de18dd06ab012c
PROJECT_OVERLAY_SHA256_ARM64=dc60947f822e2fd382aedd33bf09645b727f10b29ca7b0d2d3595c18d80f6719
