# VRCDiscordImageResizer

VRChat 等の大きな画像を Discord に貼れるサイズへ自動リサイズする Lambda。
Serverless Framework による IaC でデプロイする（構成は
[limit7412/github_notifications_slack](https://github.com/limit7412/github_notifications_slack) を雛形とする）。

## 構成

- ランタイム: `provided.al2023` / `arm64` / `ap-northeast-1`
- 単一バイナリ `bootstrap`（Swift）を 2 関数で共用し `_HANDLER` でディスパッチ
  - `receiver`: Function URL 公開・timeout 10s。Discord interaction を受理し processor を Event invoke する
  - `processor`: 非公開・timeout 120s。添付のリサイズ処理を行う
- zip 同梱物は `bootstrap` のみ（1 ファイル）

## 必要なツール

- Docker（`bootstrap` の静的クロスビルドに使用）
- Node.js / npm（Serverless Framework プラグイン）
- Serverless Framework（`npm i -g serverless`）
- AWS 認証情報（ローカルデプロイ時）

## env.yml

シークレットは `env.yml`（**gitignore 済み**・リポジトリに含めない）から注入する。
雛形は [env.yml.example](env.yml.example)。キー一覧:

| キー | 説明 |
| -- | -- |
| `DISCORD_PUBLIC_KEY` | Discord アプリの Public Key（Ed25519 署名検証用） |
| `DISCORD_BOT_TOKEN` | Discord Bot Token |
| `DISCORD_APP_ID` | Discord Application ID |

CI では S3 (`s3://limit7412-workflow-env/vrc-discord-image-resizer/<stage>/env.yml`) から取得する。

## デプロイ

### ローカル（初回・手動）

```sh
cp env.yml.example env.yml   # 値を埋める
npm install                  # serverless-plugin-scripts を取得
sls deploy --stage dev       # dev へデプロイ（before:package で bootstrap を静的ビルド）
```

`bootstrap` のビルドは [scripts/build-bootstrap.sh](scripts/build-bootstrap.sh) が
Docker(`linux/arm64`) + Swift Static Linux SDK(musl, aarch64) で完全静的バイナリを生成し、
`strip` 後に zip へ同梱する。デプロイ完了時に `receiver` の Function URL が出力される。

### CI（自動）

- `develop` への push → `dev` ステージ（[serverless-dev.yml](.github/workflows/serverless-dev.yml)）
- `master` への push → `prod` ステージ（[serverless-prod.yml](.github/workflows/serverless-prod.yml)）

いずれも OIDC（`AWS_DEPLOY_ROLE_ARN`）で AWS に認証し、S3 から `env.yml` を取得してデプロイする。
build / test は [build.yml](.github/workflows/build.yml) で実施する。
