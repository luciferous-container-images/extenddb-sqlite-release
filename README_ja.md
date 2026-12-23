# extenddb-release-sqlite

[English](README.md) | 日本語

[ExtendDB](https://github.com/ExtendDB/extenddb) を SQLite バックエンドのみでビルドした、非公式のコンテナイメージです。
ExtendDB 本体には SQLite 版のリリースビルドのコンテナイメージがないため、ここで提供しています。

```
ghcr.io/luciferous-container-images/extenddb-sqlite-release:<version>
```

- `<version>`: ExtendDB のバージョン（例: `1.3.0`）
- `latest`: 最新として公開したバージョン
- 対応アーキテクチャ: `linux/amd64` / `linux/arm64`

## 使い方

デフォルトでは `/var/lib/extenddb/extenddb.toml` を読み込んで起動します。
設定ファイルはイメージに含まれていないため、`/var/lib/extenddb` をマウントして用意してください。
設定ファイルの書き方は [ExtendDB 本体のドキュメント](https://github.com/ExtendDB/extenddb) を参照してください。

```bash
docker run --rm \
  -p 18443:18443 \
  -v "$(pwd)/data:/var/lib/extenddb" \
  ghcr.io/luciferous-container-images/extenddb-sqlite-release:latest
```

> [!NOTE]
> コンテナは UID/GID `65532`（nonroot）で動作します。ホストのディレクトリをマウントする場合は、
> そのユーザーが読み書きできる権限にしてください（例: `chown -R 65532:65532 ./data`）。

引数を指定すると `CMD` を上書きできます（`ENTRYPOINT` は `extenddb`）。

```bash
docker run --rm ghcr.io/luciferous-container-images/extenddb-sqlite-release:latest --version
```

## イメージの仕様

| 項目 | 内容 |
| --- | --- |
| ベースイメージ | `gcr.io/distroless/cc-debian13:nonroot` |
| 実行ユーザー | `65532:65532` |
| バイナリ | `/usr/local/bin/extenddb` |
| データ／作業ディレクトリ | `/var/lib/extenddb`（`HOME` も同じ） |
| 公開ポート | `18443` |
| CMD | `serve --config /var/lib/extenddb/extenddb.toml --foreground` |
| HEALTHCHECK | `extenddb healthcheck --config /var/lib/extenddb/extenddb.toml` |
| ライセンス文書 | `/usr/share/doc/extenddb/` |

## ビルド

GitHub Actions（`workflow_dispatch`）で、指定したバージョンのタグからビルドして GHCR に公開しています。

## ライセンス

ExtendDB は Apache-2.0 で提供されています。
