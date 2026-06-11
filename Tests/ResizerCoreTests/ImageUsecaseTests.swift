import Foundation
import Testing

@testable import ResizerCore

@Suite("ImageUsecase")
struct ImageUsecaseTests {
    @Test("長辺が上限以下ならサイズを変えない")
    func keepsSizeWithinLimit() throws {
        let size = try ImageUsecase.targetSize(width: 1920, height: 1080)
        #expect(size.width == 1920)
        #expect(size.height == 1080)
    }

    @Test("横長画像は長辺1920に縮小しアスペクト比を維持する")
    func shrinksLandscape() throws {
        let size = try ImageUsecase.targetSize(width: 3840, height: 2160)
        #expect(size.width == 1920)
        #expect(size.height == 1080)
    }

    @Test("縦長画像も長辺基準で縮小する")
    func shrinksPortrait() throws {
        let size = try ImageUsecase.targetSize(width: 2160, height: 3840)
        #expect(size.width == 1080)
        #expect(size.height == 1920)
    }

    @Test("拡大はしない")
    func neverUpscales() throws {
        let size = try ImageUsecase.targetSize(width: 640, height: 480)
        #expect(size.width == 640)
        #expect(size.height == 480)
    }

    @Test("縮小後の短辺は最低1pxを保証する")
    func clampsShortEdgeToOne() throws {
        let size = try ImageUsecase.targetSize(width: 10000, height: 1)
        #expect(size.width == 1920)
        #expect(size.height == 1)
    }

    @Test("0以下の画像サイズは invalidRequest エラーを投げる")
    func throwsOnInvalidSize() {
        #expect(throws: AppError.self) {
            try ImageUsecase.targetSize(width: 0, height: 1080)
        }
        #expect(throws: AppError.self) {
            try ImageUsecase.targetSize(width: 1920, height: -5)
        }
    }

    @Test("リサイズ本体は #6 まで未実装エラーを返す")
    func resizeIsNotImplementedYet() {
        #expect(throws: AppError.self) {
            try ImageUsecase.resize(Data())
        }
    }
}
