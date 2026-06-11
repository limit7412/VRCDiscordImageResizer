import Foundation

#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

// AWS Lambda Runtime API（2018-06-01）の自前アダプタ。
// 雛形（github_notifications_slack）の src/runtime/lambda.cr 相当。
// swift-aws-lambda-runtime を採用しない判断は docs/decisions/0001-lambda-runtime-loop.md を参照。

/// Lambda の1回の呼び出しを処理する関数。イベントの JSON バイト列を受け取り、応答のバイト列を返す。
typealias LambdaHandler = @Sendable (_ event: Data, _ context: LambdaContext) async throws -> Data

struct LambdaContext: Sendable {
    let requestId: String
    let deadlineMs: Int?
    let invokedFunctionArn: String?
}

struct LambdaRuntimeError: Error, CustomStringConvertible {
    let description: String

    init(_ description: String) {
        self.description = description
    }
}

struct LambdaRuntime {
    let handler: LambdaHandler

    private static func makeSession() -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        // invocation/next は次のイベントが来るまでブロックする long poll のため、タイムアウトを実質無効化する
        config.timeoutIntervalForRequest = 3600
        return URLSession(configuration: config)
    }

    private static func baseURL() throws -> URL {
        guard let api = ProcessInfo.processInfo.environment["AWS_LAMBDA_RUNTIME_API"],
              let url = URL(string: "http://\(api)/2018-06-01/runtime") else {
            throw LambdaRuntimeError("AWS_LAMBDA_RUNTIME_API が設定されていない")
        }
        return url
    }

    /// Runtime API のイベントループ。next 取得 → handler 実行 → response / error 報告を繰り返す。
    func run() async throws -> Never {
        let base = try Self.baseURL()
        let session = Self.makeSession()
        while true {
            let event: Data
            let response: URLResponse
            do {
                (event, response) = try await session.data(from: base.appendingPathComponent("invocation/next"))
            } catch {
                // long poll の一時的な接続断でプロセスを落とすとコールドスタートを誘発するため、ログを残してリトライする
                try? FileHandle.standardError.write(contentsOf: Data("invocation/next の取得に失敗、リトライする: \(error)\n".utf8))
                try await Task.sleep(nanoseconds: 1_000_000_000)
                continue
            }
            guard let http = response as? HTTPURLResponse,
                  let requestId = http.value(forHTTPHeaderField: "Lambda-Runtime-Aws-Request-Id") else {
                throw LambdaRuntimeError("invocation/next の応答に Lambda-Runtime-Aws-Request-Id が無い")
            }
            let context = LambdaContext(
                requestId: requestId,
                deadlineMs: http.value(forHTTPHeaderField: "Lambda-Runtime-Deadline-Ms").flatMap(Int.init),
                invokedFunctionArn: http.value(forHTTPHeaderField: "Lambda-Runtime-Invoked-Function-Arn")
            )
            let result: Data
            do {
                result = try await handler(event, context)
            } catch {
                try await Self.post(session, url: base.appendingPathComponent("invocation/\(requestId)/error"), body: Self.errorBody(error))
                continue
            }
            try await Self.post(session, url: base.appendingPathComponent("invocation/\(requestId)/response"), body: result)
        }
    }

    /// 初期化失敗（不明なハンドラ名等）を Runtime API に報告する
    static func reportInitError(_ message: String) async {
        guard let base = try? baseURL() else {
            return
        }
        let body = errorBody(LambdaRuntimeError(message))
        _ = try? await post(makeSession(), url: base.appendingPathComponent("init/error"), body: body)
    }

    private static func post(_ session: URLSession, url: URL, body: Data) async throws {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = body
        // URLSession は HTTP 4xx/5xx では throw しないため、報告の拒否を成功扱いにしないよう自前で確認する
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            let status = (response as? HTTPURLResponse).map { String($0.statusCode) } ?? "不明"
            let body = String(data: data, encoding: .utf8) ?? ""
            throw LambdaRuntimeError("Runtime API への POST が失敗（\(url.path), status: \(status), body: \(body)）")
        }
    }

    private static func errorBody(_ error: Error) -> Data {
        let payload: [String: String] = [
            "errorType": "\(type(of: error))",
            "errorMessage": String(describing: error),
        ]
        return (try? JSONSerialization.data(withJSONObject: payload)) ?? Data()
    }
}
