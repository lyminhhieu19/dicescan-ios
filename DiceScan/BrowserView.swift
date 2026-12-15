import SwiftUI
import UIKit
import WebKit

struct BrowserView: View {
    @ObservedObject var client: ResultClient
    @AppStorage("live_url") private var urlString: String = ""
    @State private var loadedURL: URL = URL(string: "about:blank")!

    var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    TextField("Dán link live ok365…", text: $urlString)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit { go() }
                    Button("Mở") { go() }
                        .buttonStyle(.borderedProminent)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(Color(UIColor.secondarySystemGroupedBackground))

                WebViewContainer(url: loadedURL)
            }

            if let last = client.snapshot.results.last {
                HStack(spacing: 8) {
                    Text(last.result)
                        .font(.headline).bold()
                        .foregroundStyle(resultColor(last.result))
                    Text("\(last.diceText) · \(last.total)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(.top, 62)
            }
        }
        .onAppear {
            if loadedURL.absoluteString == "about:blank", !urlString.isEmpty,
               let u = URL(string: cleaned()) {
                loadedURL = u
            }
        }
    }

    private func cleaned() -> String {
        urlString.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func go() {
        let s = cleaned()
        guard !s.isEmpty, let u = URL(string: s) else { return }
        urlString = s
        loadedURL = u
    }
}

struct WebViewContainer: UIViewRepresentable {
    let url: URL

    final class Coordinator {
        var lastURL: String?
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        let wv = WKWebView(frame: .zero, configuration: config)
        wv.allowsBackForwardNavigationGestures = true
        wv.scrollView.contentInsetAdjustmentBehavior = .never
        return wv
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        let target = url.absoluteString
        if context.coordinator.lastURL != target {
            context.coordinator.lastURL = target
            uiView.load(URLRequest(url: url))
        }
    }
}
