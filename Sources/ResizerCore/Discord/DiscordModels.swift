import Foundation

// Discord interaction まわりの Codable モデル（雛形 models レイヤ相当）。
// フィールドは必要最小限から始め、#4（署名検証・PING）/ #5（コマンド受理）/ #7（REST）で拡張する。

public enum InteractionType: Int, Codable, Sendable {
    case ping = 1
    case applicationCommand = 2
}

public struct Interaction: Codable, Sendable {
    public let id: String
    public let type: InteractionType
    public let token: String
    public let applicationId: String

    enum CodingKeys: String, CodingKey {
        case id
        case type
        case token
        case applicationId = "application_id"
    }

    public init(id: String, type: InteractionType, token: String, applicationId: String) {
        self.id = id
        self.type = type
        self.token = token
        self.applicationId = applicationId
    }
}

public struct Attachment: Codable, Sendable {
    public let id: String
    public let filename: String
    public let url: String
    public let contentType: String?
    public let width: Int?
    public let height: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case filename
        case url
        case width
        case height
        case contentType = "content_type"
    }

    public init(id: String, filename: String, url: String, contentType: String?, width: Int?, height: Int?) {
        self.id = id
        self.filename = filename
        self.url = url
        self.contentType = contentType
        self.width = width
        self.height = height
    }
}
