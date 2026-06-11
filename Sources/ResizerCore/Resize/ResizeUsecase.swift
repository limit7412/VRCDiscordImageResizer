import Foundation

// 変換フロー全体のオーケストレーション（processor 本体）。

public enum ResizeUsecase {
    /// processor 本体。添付DL → リサイズ（長辺 ≤ 1920）→ follow-up へ multipart 直接添付 →
    /// CDN URL のコピー用テキスト提示、までの一連のフロー。実装は #5〜#7。
    public static func process(_ event: Data) async throws -> Data {
        throw AppError.notImplemented("processor の変換フローは #5〜#7 で実装する")
    }
}
