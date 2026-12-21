import SwiftUI
import WebKit

// SwiftUI wrapper around the web view that Host owns.
struct ShellView: NSViewRepresentable {
    let host: Host
    func makeNSView(context: Context) -> WKWebView { host.webView }
    func updateNSView(_ nsView: WKWebView, context: Context) {}
}
