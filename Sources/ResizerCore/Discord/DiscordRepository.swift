import Foundation

// Discord REST へのアクセス（雛形 repository レイヤ相当）。具象実装は #7。
// - 添付画像のダウンロード（cdn.discordapp.com）
// - interaction follow-up への multipart 直接添付（出力チャンネル方式は不採用。#1 方針コメント参照）

public protocol DiscordRepository: Sendable {
    /// 添付画像をダウンロードする
    func downloadAttachment(url: String) async throws -> Data

    /// リサイズ済み画像を follow-up（POST /webhooks/{app_id}/{interaction_token}）に multipart で添付し、
    /// 添付結果（CDN URL を含む）を返す
    func postFollowupAttachment(
        applicationId: String,
        interactionToken: String,
        filename: String,
        image: Data
    ) async throws -> Attachment
}
