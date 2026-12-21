# samba-davix — overlay vfs_davix onto quay.io/samba.org/samba-server
# Runtime image for ABK; sambacc/smb.conf stay at deploy time.
PROJECT_NAME=samba-davix
PROJECT_KIND=overlay
PROJECT_REF=v2026.12.21a
PROJECT_PLATFORMS="linux/amd64 linux/arm64"
PROJECT_TIMEOUT_MINUTES=30
PROJECT_LATEST=true
# latest on this registry is fedora amd64 only. default-fedora-any is the F45 index (quay GC's old indexes).
PROJECT_BASE=quay.io/samba.org/samba-server:default-fedora-any@sha256:2a3b46dc558611927865c8ae01abc9e2b73f5eaba7be7e5437be9b3e2b9e90dd
PROJECT_OVERLAY_URL_TEMPLATE="https://github.com/ThorbenJ/smb-vfs-davix/releases/download/${PROJECT_REF}/vfs-davix-linux-__PAIR__.tar.gz"
PROJECT_OVERLAY_SHA256_AMD64=7988dc517f9689a527f904f3271fd16445810f94acdf569f11fae1ca3b91da07
PROJECT_OVERLAY_SHA256_ARM64=6d208fe5cc9f7e9fcd9193fad52f44670a769cc3f1246f7ef8256c23becf1619
