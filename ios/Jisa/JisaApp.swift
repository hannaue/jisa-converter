import SwiftUI
import UIKit

@main
struct JisaApp: App {
    @StateObject private var state = AppState.shared

    init() {
        // コントロールセンターのボタンが押されたら、コピーしている文章を変換する
        JisaBridge.onPaste = { AppState.shared.show(text: UIPasteboard.general.string ?? "", ocr: false) }
    }

    var body: some Scene {
        WindowGroup {
            WebView(target: state.target)
                .ignoresSafeArea()
                .background(Color(.systemBackground))
                .onOpenURL { state.handle($0) }
        }
    }
}

/// どのページ（と変換する文章）を表示するか
@MainActor
final class AppState: ObservableObject {
    static let shared = AppState()
    static let base = URL(string: "https://jisa-converter.vercel.app/")!

    struct Target: Equatable {
        let url: URL
        let id = UUID()
    }

    @Published var target = Target(url: AppState.base)

    /// 文章を変換画面に入れる。ocr=true のときはスクショ由来のノイズ（時計・既読など）を除く
    func show(text: String, ocr: Bool) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { target = Target(url: Self.base); return }
        let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? ""
        let url = URL(string: Self.base.absoluteString + "#" + (ocr ? "ocr=" : "q=") + encoded) ?? Self.base
        target = Target(url: url)
    }

    /// jisa://paste, jisa://open, jisa://convert?text=...&ocr=1
    func handle(_ url: URL) {
        guard url.scheme == "jisa" else { return }
        switch url.host {
        case "paste":
            show(text: UIPasteboard.general.string ?? "", ocr: false)
        case "convert":
            let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
            let text = items.first { $0.name == "text" }?.value ?? ""
            let ocr = items.first { $0.name == "ocr" }?.value == "1"
            show(text: text, ocr: ocr)
        default:
            break
        }
    }
}
