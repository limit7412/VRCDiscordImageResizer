import Foundation

// receiver → processor の lambda:InvokeFunction（InvocationType=Event, SigV4 署名）。
// 実装は #5（SigV4 スパイク含む）。

public protocol AwsRepository: Sendable {
    /// processor 関数を非同期（Event）で起動する
    func invokeAsync(functionName: String, payload: Data) async throws
}
