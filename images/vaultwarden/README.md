# vaultwarden

Debian-slim rebuild of [dani-garcia/vaultwarden](https://github.com/dani-garcia/vaultwarden) with the `s3` cargo feature on and the AWS SDK credential chain patched out.

`ghcr.io/thorbenj/vaultwarden` is the official `docker/Dockerfile.debian` plus `DB=sqlite,mysql,postgresql,s3`. Stock `vaultwarden/server` tests S3 in CI and ships without it. This image is for S3-compatible stores (RustFS, MinIO, Amazon S3 with explicit keys) without compiling `aws-config` SSO/IMDS.

Tag equals the upstream release (`PROJECT_REF` in `../vaultwarden.sh`). Refresh the patch and the pin together.

## This image owns

- OpenDAL S3 (`s3://` `DATA_FOLDER` / attachment paths)
- SigV4 via OpenDAL/reqsign
- SQLite, MySQL, and PostgreSQL (same as stock)

It does not compile `aws-config`, `aws-credential-types`, or `aws-smithy-runtime-api`. There is no `aws sso login` / instance-profile chain.

## Deploy owns

Keys and endpoint on the URI (or OpenDAL env loaders). Example for an in-cluster store:

```text
s3://bucket?endpoint=http://rustfs-svc.storage-system.svc:9000&access_key_id=…&secret_access_key=…&region=us-east-1&enable_virtual_host_style=false&default_storage_class=STANDARD
```

`TMP_FOLDER` and `TEMPLATES_FOLDER` stay local paths. SQLite still needs a local file; Postgres is `DATABASE_URL`.

## License

The image is AGPL-3.0-only (upstream). The catalog repo is MIT. The first GHCR package is private until set public.
