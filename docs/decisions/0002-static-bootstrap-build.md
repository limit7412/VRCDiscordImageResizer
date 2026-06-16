# 0002: bootstrap は Static Linux SDK(musl, aarch64) の完全静的ビルドを採用する

- 日付: 2026-06-16
- 状態: 採用
- 関連: #3（Serverless Framework による IaC / ビルドフックのスパイク）

## 文脈

`provided.al2023` / `arm64` の Lambda に載せる `bootstrap` を、macOS / Apple Silicon の
開発機からでも再現性高くビルドする必要がある。issue #3 のビルドフックには 2 候補があった。

- 第一候補: Swift コンテナ + **Static Linux SDK（musl, aarch64）** で完全静的バイナリ
- 代替: `swift build --static-swift-stdlib`（al2023 互換イメージでビルドし glibc 動的リンク許容）

## 検証（スパイク）

第一候補を [scripts/build-bootstrap.sh](../../scripts/build-bootstrap.sh) として実装し、
ローカル（Apple Silicon / Docker）で検証した。

- `docker run --platform linux/arm64 swift:6.3.2-noble` 内で
  `swift sdk install`（musl SDK）→ `swift build --swift-sdk aarch64-swift-linux-musl -c release`
- 生成物: `ELF 64-bit LSB executable, ARM aarch64, statically linked`
- `strip` 後サイズ: 約 57MB（strip 前は約 156MB）
- `sls deploy --stage dev` が一発成功し、`bootstrap` のみ 1 ファイルの zip が生成された
- デプロイ後、`receiver` / `processor` を実 invoke し、`_HANDLER` ディスパッチと
  自前 Runtime ループ（[0001](0001-lambda-runtime-loop.md)）が al2023 上で動作することを確認した

## 判断

**第一候補（musl 完全静的）を採用する。**

- 完全静的なので al2023 のグリブク等のランタイム差異に依存せず、移植性が高い
- 自前 Runtime（依存ゼロ）と相性が良く、SDK クロスビルドが単純
- ローカル初回デプロイが通ることを確認済みで、CI（build.yml と同一 SDK / チェックサム）とも整合する

## 再考の条件

- musl で解決できない C 依存（将来の画像処理ライブラリ等）が出た場合は
  代替（al2023 互換イメージ + glibc 動的リンク）を再評価する
