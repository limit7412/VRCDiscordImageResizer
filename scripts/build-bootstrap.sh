#!/usr/bin/env bash
# serverless の before:package:createDeploymentArtifacts フックから呼ばれ、
# Lambda(provided.al2023, arm64) 用の完全静的 bootstrap をビルドする。
#
# macOS / Apple Silicon でも Lambda 互換バイナリを得るため linux/arm64 を明示し、
# Swift 公式イメージ + Static Linux SDK(musl, aarch64) でクロスビルドする
# （issue #3 のスパイクで第一候補の「musl 完全静的」を採用）。
# 雛形 github_notifications_slack の Crystal 静的ビルドフックを Swift に置換したもの。
#
# - .build-musl をスクラッチに使い、ホストの .build(Apple ネイティブ)を汚さない
# - 生成物の chmod はコンテナ内(root)で行う。Linux ランナーでは root 所有になり
#   コンテナ外の runner ユーザーでは chmod できないため。
# - --rm でコンテナごと破棄されるため、SDK は $PWD/.swiftpm(gitignore 済み)を
#   /root/.swiftpm にマウントしてホスト側へキャッシュし、毎回の再ダウンロードを避ける。
set -euo pipefail

SWIFT_IMAGE="swift:6.3.2-noble"
STATIC_SDK_URL="https://download.swift.org/swift-6.3.2-release/static-sdk/swift-6.3.2-RELEASE/swift-6.3.2-RELEASE_static-linux-0.1.0.artifactbundle.tar.gz"
STATIC_SDK_CHECKSUM="3fd798bef6f4408f1ea5a6f94ce4d4052830c4326ab85ebc04f983f01b3da407"
SDK_NAME="aarch64-swift-linux-musl"

mkdir -p .swiftpm
docker run --rm --platform linux/arm64 \
  -v "$PWD":/work -w /work \
  -v "$PWD/.swiftpm":/root/.swiftpm \
  "$SWIFT_IMAGE" \
  sh -euc "
    # swift sdk list はバンドル ID(swift-...-static-linux-...)を返す。ビルド時の
    # --swift-sdk に渡すターゲット三つ組(aarch64-swift-linux-musl)とは別物なので、
    # キャッシュ済み判定はバンドル ID 側(static-linux)で行う。
    if ! swift sdk list 2>/dev/null | grep -q 'static-linux'; then
      swift sdk install '$STATIC_SDK_URL' --checksum '$STATIC_SDK_CHECKSUM'
    fi
    swift build --swift-sdk '$SDK_NAME' -c release --product bootstrap --scratch-path .build-musl
    cp \".build-musl/$SDK_NAME/release/bootstrap\" ./bootstrap
    # debug_info を落として zip サイズ・コールドスタートを削減する
    strip ./bootstrap
    chmod +x ./bootstrap
  "

echo "bootstrap をビルドしました:"
ls -la ./bootstrap
file ./bootstrap || true
