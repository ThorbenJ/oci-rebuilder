# samba-davix — overlay vfs_davix onto quay.io/samba.org/samba-server
# Runtime image for ABK; sambacc/smb.conf stay at deploy time.
PROJECT_NAME=samba-davix
PROJECT_KIND=overlay
PROJECT_REF=v2026.12.21a
PROJECT_PLATFORMS="linux/amd64 linux/arm64"
PROJECT_TIMEOUT_MINUTES=30
PROJECT_LATEST=true
# latest on this registry is fedora amd64 only. default-fedora-any is the F45/Samba 4.25.3 index.
PROJECT_BASE=quay.io/samba.org/samba-server:default-fedora-any@sha256:130246d8aaa455c1267491fa7aa643cbc00dc2c6d0f84269cb15fee4e7305216
PROJECT_OVERLAY_URL_TEMPLATE="https://github.com/ThorbenJ/smb-vfs-davix/releases/download/${PROJECT_REF}/vfs-davix-linux-__PAIR__.tar.gz"
PROJECT_OVERLAY_SHA256_AMD64=7988dc517f9689a527f904f3271fd16445810f94acdf569f11fae1ca3b91da07
PROJECT_OVERLAY_SHA256_ARM64=6d208fe5cc9f7e9fcd9193fad52f44670a769cc3f1246f7ef8256c23becf1619
