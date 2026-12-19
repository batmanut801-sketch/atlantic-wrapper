import SwiftUI
import WebKit

struct WrapperView: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = WKWebsiteDataStore.default()
        config.allowsInlineMediaPlayback = true
        config.defaultWebpagePreferences.allowsContentJavaScript = true
        let controller = config.userContentController
        for item in WrapperConfig.userscripts {
            guard let url = Bundle.main.url(forResource: item.file, withExtension: "js"),
                  let code = try? String(contentsOf: url, encoding: .utf8) else {
                print("Userscript file missing: \(item.file)")
                continue
            }
            controller.addUserScript(WKUserScript(
                source: code,
                injectionTime: item.atStart ? .atDocumentStart : .atDocumentEnd,
                forMainFrameOnly: false
            ))
        }
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        let start = {
            if let url = URL(string: WrapperConfig.startURL) {
                webView.load(URLRequest(url: url))
            }
        }
        let group = DispatchGroup()
        guard let store = WKContentRuleListStore.default() else {
            start()
            return webView
        }
        for (index, name) in WrapperConfig.ruleLists.enumerated() {
            guard let file = Bundle.main.url(forResource: name, withExtension: "json"),
                  let json = try? String(contentsOf: file, encoding: .utf8) else {
                print("Rule list file missing: \(name)")
                continue
            }
            group.enter()
            store.compileContentRuleList(forIdentifier: "WebRapRules-\(index)", encodedContentRuleList: json) { list, error in
                DispatchQueue.main.async {
                    if let list = list {
                        controller.add(list)
                    } else if let error = error {
                        print("Rule list error: \(error)")
                    }
                    group.leave()
                }
            }
        }
        group.notify(queue: .main) {
            start()
        }
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    /// Stops navigations that leave the main site when redirect blocking is on.
    final class Coordinator: NSObject, WKNavigationDelegate {
        private func bare(_ host: String?) -> String {
            let h = (host ?? "").lowercased()
            return h.hasPrefix("www.") ? String(h.dropFirst(4)) : h
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard WrapperConfig.blockRedirects,
                  navigationAction.targetFrame?.isMainFrame ?? true,
                  let target = navigationAction.request.url,
                  let scheme = target.scheme?.lowercased(), scheme == "http" || scheme == "https",
                  let main = URL(string: WrapperConfig.startURL) else {
                decisionHandler(.allow)
                return
            }
            let a = bare(main.host)
            let b = bare(target.host)
            if a == b || a.hasSuffix("." + b) || b.hasSuffix("." + a) {
                decisionHandler(.allow)
            } else {
                decisionHandler(.cancel)
            }
        }
    }
}
