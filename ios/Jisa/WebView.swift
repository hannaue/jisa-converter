import SwiftUI
import UIKit
import WebKit

/// Web 版の時差コンバーターをアプリの中に表示する。
/// 通常は公開中のサイトを開き、電波がないときはアプリに同梱したコピー（Web/index.html）を開く。
struct WebView: UIViewRepresentable {
    let target: AppState.Target

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        // アプリの中だと分かるようにする(サイトの訪問者として二重に数えないため)
        config.applicationNameForUserAgent = "Mobile/15E148 JisaApp/1"
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.isOpaque = false
        webView.backgroundColor = .systemBackground
        webView.scrollView.backgroundColor = .systemBackground
        // ページ側で safe area（env(safe-area-inset-*)）を扱うので、余白は自動で足さない
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        context.coordinator.load(target, in: webView)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard context.coordinator.current?.id != target.id else { return }
        context.coordinator.load(target, in: webView)
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        var current: AppState.Target?
        private var usingBundled = false

        func load(_ target: AppState.Target, in webView: WKWebView) {
            current = target
            if usingBundled {
                loadBundled(in: webView)
            } else {
                webView.load(URLRequest(url: target.url))
            }
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            guard !usingBundled else { return }
            usingBundled = true
            loadBundled(in: webView)
        }

        private func loadBundled(in webView: WKWebView) {
            guard let file = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "Web") else { return }
            var url = file
            if let fragment = current?.url.fragment(percentEncoded: true),
               let withFragment = URL(string: file.absoluteString + "#" + fragment) {
                url = withFragment
            }
            webView.loadFileURL(url, allowingReadAccessTo: file.deletingLastPathComponent())
        }

        // 外部リンクや新しいウィンドウ（target=_blank）は Safari で開く
        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                     for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if let url = navigationAction.request.url { UIApplication.shared.open(url) }
            return nil
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = navigationAction.request.url else { return decisionHandler(.allow) }
            let isOwn = url.isFileURL || url.host == AppState.base.host || url.scheme == "about" || url.scheme == "blob" || url.scheme == "data"
            if navigationAction.targetFrame?.isMainFrame == true, !isOwn {
                UIApplication.shared.open(url)
                return decisionHandler(.cancel)
            }
            decisionHandler(.allow)
        }
    }
}
