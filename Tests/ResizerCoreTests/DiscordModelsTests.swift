import Foundation
import Testing

@testable import ResizerCore

@Suite("Discord Models")
struct DiscordModelsTests {
    @Test("PING interaction をデコードできる")
    func decodesPingInteraction() throws {
        let json = Data("""
        {
            "id": "123456789012345678",
            "application_id": "987654321098765432",
            "type": 1,
            "token": "interaction-token"
        }
        """.utf8)
        let interaction = try JSONDecoder().decode(Interaction.self, from: json)
        #expect(interaction.type == .ping)
        #expect(interaction.id == "123456789012345678")
        #expect(interaction.applicationId == "987654321098765432")
        #expect(interaction.token == "interaction-token")
    }

    @Test("attachment をデコードできる（任意フィールド欠落も許容）")
    func decodesAttachment() throws {
        let json = Data("""
        {
            "id": "111111111111111111",
            "filename": "photo.png",
            "url": "https://cdn.discordapp.com/attachments/1/2/photo.png"
        }
        """.utf8)
        let attachment = try JSONDecoder().decode(Attachment.self, from: json)
        #expect(attachment.filename == "photo.png")
        #expect(attachment.contentType == nil)
        #expect(attachment.width == nil)
    }
}
