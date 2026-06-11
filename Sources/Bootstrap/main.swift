import Foundation
import ResizerCore

// 雛形（github_notifications_slack）の src/main.cr 相当。
// serverless.yml の handler 文字列が _HANDLER として渡るので、
// 単一バイナリ bootstrap を receiver / processor の両関数で共用しディスパッチする。

let handlerName = ProcessInfo.processInfo.environment["_HANDLER"] ?? ""

let handler: LambdaHandler
switch handlerName {
case "receiver":
    handler = { event, _ in
        try await DiscordUsecase.handleInteraction(event)
    }
case "processor":
    handler = { event, _ in
        try await ResizeUsecase.process(event)
    }
default:
    await LambdaRuntime.reportInitError("不明なハンドラ名: \(handlerName)")
    try? FileHandle.standardError.write(contentsOf: Data("不明なハンドラ名: \(handlerName)\n".utf8))
    exit(1)
}

try await LambdaRuntime(handler: handler).run()
