# 0001: Lambda Runtime API ループは自前実装を採用する

- 日付: 2026-06-11
- 状態: 採用
- 関連: #2（issue #1 方針コメントの「Runtime API ループは自前実装を第一候補とし、swift-aws-lambda-runtime との比較はここで判断する」）

## 文脈

`Bootstrap` ターゲットには Lambda Runtime API（`/2018-06-01/runtime`）のイベントループが必要。
選択肢は (a) 雛形 github_notifications_slack の `src/runtime/lambda.cr` と同様の自前実装、
(b) 公式ライブラリ [swift-aws-lambda-runtime](https://github.com/swift-server/swift-aws-lambda-runtime) の採用。

## 比較

| 観点 | 自前実装 | swift-aws-lambda-runtime |
| -- | -- | -- |
| コード量 | 約60行（`Sources/Bootstrap/Runtime/Lambda.swift`） | 依存追加＋ハンドラ適合コード |
| 依存 | ゼロ（Foundation / FoundationNetworking のみ） | SwiftNIO 一式（swift-nio, swift-log 等）を引き込む |
| ビルド時間・バイナリサイズ | 最小。Static Linux SDK クロスビルドも依存解決なしで単純 | NIO 一式のビルドが乗る。静的リンクのバイナリサイズも増える |
| 機能 | next 取得 → handler 実行 → response / error 報告のみ | ストリーミング応答、ライフサイクル管理、構造化ロギング等 |
| 本プロジェクトの要件 | request/response の単純ループ・2ハンドラのみで十分 | 過剰（ストリーミング・拡張APIは不要） |
| 雛形との対応 | `src/runtime/lambda.cr` の写像そのもの | 構成が雛形から乖離する |
| 保守リスク | Runtime API は2018年から安定しており変更頻度が低い | 公式メンテナンスに追従が必要（v2 は API 変動があった） |

## 判断

**自前実装を採用する。**

- 本プロジェクトの Lambda は「JSON イベントを受けて JSON を返す」だけで、Runtime API の必須エンドポイントは
  `invocation/next` / `invocation/{id}/response` / `invocation/{id}/error` / `init/error` の4つに閉じる。
- 依存ゼロにより Static Linux SDK（musl）クロスビルドが単純になり、zip サイズ・コールドスタートにも有利。
- 雛形の構成（自前 runtime アダプタ）をそのまま写像でき、将来のローカル常駐版では
  Bootstrap ごと Gateway WebSocket アダプタに差し替える設計意図とも整合する。

## 再考の条件

- 応答ストリーミングや Lambda 拡張 API が必要になった場合
- 並行 invocation 処理・高度なライフサイクル管理が必要になった場合

その際は swift-aws-lambda-runtime v2 への置き換えを再評価する（ResizerCore は Lambda 非依存のため、影響は Bootstrap に閉じる）。
再評価の際の調査メモ（v2 のストリーミング閉包 API・依存への影響等）は #13 に記録している。
