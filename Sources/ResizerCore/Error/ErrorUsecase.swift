import Foundation

// ユーザー向け / ログ向けのエラー整形（雛形 error/usecase 相当）。

public enum AppError: Error, Equatable, Sendable {
    /// 後続 issue で実装予定の箇所に到達した
    case notImplemented(String)
    /// interaction の内容が処理対象外（画像なし等）
    case invalidRequest(String)
}

public enum ErrorUsecase {
    /// ephemeral 応答に載せるユーザー向け文言
    public static func userMessage(for error: Error) -> String {
        switch error {
        case AppError.invalidRequest(let reason):
            return "画像を処理できませんでした: \(reason)"
        case AppError.notImplemented:
            return "この機能はまだ利用できません。"
        default:
            return "画像の変換中にエラーが発生しました。時間をおいて再度お試しください。"
        }
    }

    /// CloudWatch Logs 向けの1行表現
    public static func logMessage(for error: Error) -> String {
        "[\(type(of: error))] \(String(describing: error))"
    }
}
