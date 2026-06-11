import Foundation
import Testing

@testable import ResizerCore

@Suite("ErrorUsecase")
struct ErrorUsecaseTests {
    @Test("invalidRequest は理由つきのユーザー向け文言になる")
    func userMessageForInvalidRequest() {
        let message = ErrorUsecase.userMessage(for: AppError.invalidRequest("画像が添付されていません"))
        #expect(message == "画像を処理できませんでした: 画像が添付されていません")
    }

    @Test("未知のエラーは汎用文言になる")
    func userMessageForUnknownError() {
        struct SomeError: Error {}
        let message = ErrorUsecase.userMessage(for: SomeError())
        #expect(message.contains("エラーが発生しました"))
    }

    @Test("ログ向け文言はエラー型名を含む")
    func logMessageContainsErrorType() {
        let message = ErrorUsecase.logMessage(for: AppError.notImplemented("x"))
        #expect(message.hasPrefix("[AppError]"))
    }
}
