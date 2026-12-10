import SwiftUI
import UIKit

@main
struct JisaApp: App {
    @StateObject private var state = AppState.shared
    @Environment(\.scenePhase) private var scene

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
                .onChange(of: scene) { _, phase in
                    if phase == .active { OpenCounter.record("jisa") }
                }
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

/// アプリを開いた回数を、自分のまとめページ(site-counter)に数える。
/// 送るのはアプリの名前と「この iPhone で今日はじめて開いたか」だけ。名前や ID は送らない。
enum OpenCounter {
    static func record(_ app: String) {
        #if !DEBUG
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo") ?? .current
        let c = calendar.dateComponents([.year, .month, .day], from: Date())
        let today = String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
        let key = "openCounterDay"
        let first = UserDefaults.standard.string(forKey: key) != today
        if first { UserDefaults.standard.set(today, forKey: key) }
        guard let url = URL(string: "https://site-counter.site-counter.workers.dev/app") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("text/plain", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: ["a": app, "n": first ? 1 : 0])
        URLSession.shared.dataTask(with: request).resume()
        #endif
    }
}
