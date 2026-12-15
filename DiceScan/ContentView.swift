import SwiftUI

struct ContentView: View {
    @StateObject private var client = ResultClient()

    var body: some View {
        TabView {
            ScanView(client: client)
                .tabItem { Label("Quét", systemImage: "die.face.5") }

            HistoryView(client: client)
                .tabItem { Label("Lịch sử", systemImage: "list.bullet") }

            BrowserView(client: client)
                .tabItem { Label("Xem live", systemImage: "safari") }
        }
        .onAppear { client.start() }
    }
}
