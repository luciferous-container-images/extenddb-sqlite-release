# extenddb-release-sqlite

English | [日本語](README_ja.md)

An unofficial container image of [ExtendDB](https://github.com/ExtendDB/extenddb) built with the SQLite backend only.
ExtendDB itself does not provide a release container image for the SQLite backend, so it is provided here.

```
ghcr.io/luciferous-container-images/extenddb-sqlite-release:<version>
```

- `<version>`: ExtendDB version (e.g. `1.3.0`)
- `latest`: the version most recently published as latest
- Supported architectures: `linux/amd64` / `linux/arm64`

## Usage

By default, the container starts with `/var/lib/extenddb/extenddb.toml`.
The config file is not included in the image, so mount `/var/lib/extenddb` and provide it there.
For how to write the config file, see the [ExtendDB documentation](https://github.com/ExtendDB/extenddb).

```bash
docker run --rm \
  -p 18443:18443 \
  -v "$(pwd)/data:/var/lib/extenddb" \
  ghcr.io/luciferous-container-images/extenddb-sqlite-release:latest
```

> [!NOTE]
> The container runs as UID/GID `65532` (nonroot). When mounting a host directory,
> make sure that user can read and write it (e.g. `chown -R 65532:65532 ./data`).

You can override `CMD` by passing arguments (`ENTRYPOINT` is `extenddb`).

```bash
docker run --rm ghcr.io/luciferous-container-images/extenddb-sqlite-release:latest --version
```

## Image details

| Item | Value |
| --- | --- |
| Base image | `gcr.io/distroless/cc-debian13:nonroot` |
| User | `65532:65532` |
| Binary | `/usr/local/bin/extenddb` |
| Data / working directory | `/var/lib/extenddb` (also `HOME`) |
| Exposed port | `18443` |
| CMD | `serve --config /var/lib/extenddb/extenddb.toml --foreground` |
| HEALTHCHECK | `extenddb healthcheck --config /var/lib/extenddb/extenddb.toml` |
| License documents | `/usr/share/doc/extenddb/` |

## Build

Images are built from the specified version tag and published to GHCR by GitHub Actions (`workflow_dispatch`).

## License

ExtendDB is licensed under Apache-2.0.
