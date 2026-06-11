import CStb
import Foundation

// リサイズ純ロジック（Data in → Data out）。stb を使った実体は #6 で実装する。

public enum ImageUsecase {
    /// 出力画像の長辺上限（仕様 §5: 長辺 ≤ 1920）
    public static let maxLongEdge = 1920

    /// 長辺が maxLongEdge に収まる出力サイズを計算する。アスペクト比は維持し、拡大はしない。
    /// 不正なサイズ（破損画像のメタデータ等）は AppError.invalidRequest を投げる。
    public static func targetSize(
        width: Int,
        height: Int,
        maxLongEdge: Int = ImageUsecase.maxLongEdge
    ) throws -> (width: Int, height: Int) {
        guard width > 0 && height > 0 else {
            throw AppError.invalidRequest("画像サイズが不正です（width: \(width), height: \(height)）")
        }
        let longEdge = max(width, height)
        guard longEdge > maxLongEdge else {
            return (width, height)
        }
        let scale = Double(maxLongEdge) / Double(longEdge)
        let scaled = { (edge: Int) in max(1, Int((Double(edge) * scale).rounded())) }
        return width >= height
            ? (maxLongEdge, scaled(height))
            : (scaled(width), maxLongEdge)
    }

    /// 画像バイト列を長辺 maxLongEdge 以下へリサイズする（JPEG / PNG 必須）。stb による実装は #6。
    public static func resize(_ data: Data) throws -> Data {
        throw AppError.notImplemented("リサイズ実装（stb interop）は #6 で行う")
    }
}
