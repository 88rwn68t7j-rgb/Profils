import SwiftUI
import WebKit

@MainActor
final class Browser: NSObject, ObservableObject, WKUIDelegate {
    let webView: WKWebView
    @Published var address = ""
    private var observation: NSKeyValueObservation?

    init(profile: Profile) {
        let config = WKWebViewConfiguration()
        // Stockage séparé pour chaque profil (iOS 17+).
        config.websiteDataStore = WKWebsiteDataStore(forIdentifier: profile.id)
        config.allowsInlineMediaPlayback = true
        webView = WKWebView(frame: .zero, configuration: config)
        super.init()
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        observation = webView.observe(\.url) { [weak self] view, _ in
            Task { @MainActor in self?.address = view.url?.absoluteString ?? "" }
        }
        Task {
            if let rules = await Self.blockRules() {
                webView.configuration.userContentController.add(rules)
            }
            go(profile.home)
        }
    }

    func go(_ text: String) {
        let t = text.trimmingCharacters(in: .whitespaces)
        var url: URL?
        if t.hasPrefix("http://") || t.hasPrefix("https://") {
            url = URL(string: t)
        } else if t.contains(".") && !t.contains(" ") {
            url = URL(string: "https://" + t)
        } else {
            var search = URLComponents(string: "https://duckduckgo.com/")!
            search.queryItems = [URLQueryItem(name: "q", value: t)]
            url = search.url
        }
        if let url { webView.load(URLRequest(url: url)) }
    }

    // Les liens qui ouvrent une nouvelle fenêtre restent dans le même profil.
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if action.targetFrame == nil { webView.load(action.request) }
        return nil
    }

    static func blockRules() async -> WKContentRuleList? {
        let domains = ["doubleclick\\\\.net", "google-analytics\\\\.com", "googletagmanager\\\\.com",
                       "connect\\\\.facebook\\\\.net", "scorecardresearch\\\\.com", "hotjar\\\\.com"]
        let rules = domains.map {
            "{\"trigger\":{\"url-filter\":\"\($0)\",\"load-type\":[\"third-party\"]},\"action\":{\"type\":\"block\"}}"
        }.joined(separator: ",")
        return try? await WKContentRuleListStore.default()
            .compileContentRuleList(forIdentifier: "trackers", encodedContentRuleList: "[\(rules)]")
    }
}

struct WebContainer: UIViewRepresentable {
    let webView: WKWebView
    func makeUIView(context: Context) -> WKWebView { webView }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

struct BrowserView: View {
    let profile: Profile
    @StateObject private var browser: Browser
    @State private var input = ""

    init(profile: Profile) {
        self.profile = profile
        _browser = StateObject(wrappedValue: Browser(profile: profile))
    }

    var body: some View {
        VStack(spacing: 0) {
            TextField("Adresse ou recherche", text: $input)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.webSearch)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .onSubmit { browser.go(input) }
                .padding(8)
            WebContainer(webView: browser.webView)
        }
        .onChange(of: browser.address) { _, new in input = new }
        .navigationTitle(profile.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .bottomBar) {
                Button { browser.webView.goBack() } label: { Image(systemName: "chevron.left") }
                Spacer()
                Button { browser.webView.goForward() } label: { Image(systemName: "chevron.right") }
                Spacer()
                Button { browser.webView.reload() } label: { Image(systemName: "arrow.clockwise") }
            }
        }
    }
}
