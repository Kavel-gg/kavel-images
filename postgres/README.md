# Kavel PostgreSQL image

`ghcr.io/kavel-gg/postgres`: the server image of the **Kavel PostgreSQL** Pelican
egg (`infra/pelican/eggs/egg-kavel-postgres.yaml` in the panel repository). One
tag per minor and one per major, for amd64 and arm64.

It is the official `postgres:<minor>-alpine` image plus what the egg's start
script needs: GNU `tar` (for `tar --zstd`), `zstd`, `openssl`, `ca-certificates`,
`tini`, `iproute2`. It runs like a Pelican yolk: user `container` (uid 1000),
home and workdir `/home/container`, `tini -g` as PID 1, and an entrypoint that
replaces `{{VAR}}` in `$STARTUP` and runs it with `ash -c`. Unlike the yolks it
doesn't `eval` the line or print the expanded form, so a variable holding a
secret never reaches the console.

| Minor (`versions`) | Tags |
|---|---|
| 15.20 | `:15.20`, `:15` |
| 16.16 | `:16.16`, `:16` |
| 17.12 | `:17.12`, `:17` |
| 18.7 | `:18.7`, `:18` (default for new databases) |
| 19.0 | `:19.0`, `:19` |

The cluster is created by the egg's start script on the first start, with the
image's own binaries, so the egg's install container doesn't need to match the
major. A server runs `:<minor>` (Kavel sets the exact tag; see
`api/internal/databases/versions.go` in the panel repository); the egg lists
`:<major>` per major.

## Building

CI (`.github/workflows/postgres.yml`) builds every minor in `versions` on each
push to the default branch that touches `postgres/`, or by hand (Actions → postgres → Run
workflow), and pushes both tags. The package is linked to this repository
(`org.opencontainers.image.source`), so it takes this repository's visibility.

New minor: change the line in `versions` and the catalog in the panel's
`api/internal/databases/versions.go`, push both, deploy the panel. New major:
add a line here, an entry in the egg's `docker_images` and a template in the panel.

By hand (multi-arch needs a buildx builder with QEMU, or both architectures):

```bash
cd postgres
v=18.7
docker buildx build --platform linux/amd64,linux/arm64 --build-arg PG_VERSION=$v \
  -t ghcr.io/kavel-gg/postgres:$v -t ghcr.io/kavel-gg/postgres:${v%%.*} --push .
```

Local, native architecture only:

```bash
docker build --build-arg PG_VERSION=17.12 -t kavel-postgres-test:17.12 postgres
```

## Testing

The end-to-end test of the egg with these images lives in the panel repository
(`scripts/test-postgres-egg.sh`); it builds from `$KAVEL_IMAGES/postgres`
(default `~/Kavel-images/postgres`).
