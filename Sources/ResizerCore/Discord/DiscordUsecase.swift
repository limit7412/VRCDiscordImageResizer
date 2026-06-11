import Foundation

// interaction の解釈と署名検証（雛形 usecase レイヤ相当）。

public enum DiscordUsecase {
    /// receiver 本体。Ed25519 署名検証・PING/PONG 応答は #4、
    /// メッセージコマンド受理・deferred 応答・processor 非同期起動は #5 で実装する。
    public static func handleInteraction(_ event: Data) async throws -> Data {
        throw AppError.notImplemented("receiver の interaction 処理は #4 / #5 で実装する")
    }
}
