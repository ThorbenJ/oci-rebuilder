# samba-davix

Ready-to-run Samba in front of WebDAV, with a Nextcloud dialect and Nextcloud sidecar mode.

`ghcr.io/thorbenj/samba-davix` overlays a [vfs_davix](https://github.com/ThorbenJ/smb-vfs-davix) release tarball onto official Fedora `samba-server`. Clients speak SMB; vfs_davix talks HTTP/WebDAV. The Nextcloud dialect does chunked upload. Sidecar k8s mode mints an occ device token after a successful SMB login (`davix:occ protocol=k8s`): vfs `execvp`s `/usr/bin/kubectl` with the in-cluster ServiceAccount.

Tag equals the vfs_davix release (`PROJECT_REF` in `../samba-davix.sh`). The image keeps `samba-container` as the command.

## This image owns

- `davix.so`, `libdavix+`, and the Fedora packages they need
- official static `kubectl` at `/usr/bin/kubectl` (v1.37.3 from `dl.k8s.io`; Apache-2.0)
- staging dir `/var/cache/vfs-davix` (mode 1777)
- layout so Fedora’s helper tree matches what this `smbd` execs

Fedora `samba-dcerpc` installs `samba-dcerpcd` and `samba-bgqd` under `/usr/libexec/samba/`. This build’s `SBINDIR` is `/usr/bin`, and `smbd` starts named-pipe RPC (SAMR, LSA, …) as `SBINDIR/samba-dcerpcd` — no `PATH`, no env. The overlay links every `/usr/libexec/samba/samba-*` into `/usr/bin`. `rpcd_*` stay in libexec for `samba-dcerpcd --libexec-rpcds`.

## Deploy owns

sambacc / `smb.conf`, users, passdb, PHP, occ. Those stay at deploy time (ABK). Do not bake them here.
