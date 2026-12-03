import AppIntents
import Foundation
import UniformTypeIdentifiers
import UIKit
import Vision

/// ショートカット用：画像（スクリーンショット）の中の日時を読み取って変換する。
/// 「スクリーンショットを撮る」→「画像の時間を変換」の2つだけで、今の画面を変換できる。
struct ConvertImageIntent: AppIntent {
    static let title: LocalizedStringResource = "画像の時間を変換"
    static let description = IntentDescription("スクリーンショットなどの画像から日時を読み取り、各地の時刻に変換します。文字の読み取りは iPhone の中だけで行います。")
    static let openAppWhenRun = true

    @Parameter(title: "画像", supportedContentTypes: [.image])
    var image: IntentFile

    @MainActor
    func perform() async throws -> some IntentResult {
        let text = try await TextRecognizer.recognize(image.data)
        AppState.shared.show(text: text, ocr: true)
        return .result()
    }
}

/// ショートカット用：文章の中の日時を変換する
struct ConvertTextIntent: AppIntent {
    static let title: LocalizedStringResource = "文章の時間を変換"
    static let description = IntentDescription("文章から日時を読み取り、各地の時刻に変換します。")
    static let openAppWhenRun = true

    @Parameter(title: "文章")
    var text: String

    @MainActor
    func perform() async throws -> some IntentResult {
        AppState.shared.show(text: text, ocr: false)
        return .result()
    }
}

/// 「ショートカット」アプリやSiriにすぐ出てくる操作
struct JisaShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ConvertClipboardIntent(),
            phrases: ["\(.applicationName)でコピーした時間を変換", "Convert copied time with \(.applicationName)"],
            shortTitle: "コピーを変換",
            systemImageName: "doc.on.clipboard"
        )
    }
}

/// Vision で画像の文字を読み取る（日本語・英語、端末内で処理）
enum TextRecognizer {
    static func recognize(_ data: Data) async throws -> String {
        guard let cgImage = UIImage(data: data)?.cgImage else { return "" }
        return try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                let observations = (request.results as? [VNRecognizedTextObservation]) ?? []
                // 上から下の順に並べる（Vision の座標は左下が原点）
                let lines = observations
                    .sorted { $0.boundingBox.minY > $1.boundingBox.minY }
                    .compactMap { $0.topCandidates(1).first?.string }
                continuation.resume(returning: lines.joined(separator: "\n"))
            }
            request.recognitionLevel = .accurate
            request.recognitionLanguages = ["ja-JP", "en-US"]
            request.usesLanguageCorrection = true
            do {
                try VNImageRequestHandler(cgImage: cgImage).perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}
