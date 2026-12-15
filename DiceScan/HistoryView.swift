import SwiftUI
import UIKit

struct HistoryView: View {
    @ObservedObject var client: ResultClient

    private var items: [DiceResult] {
        Array(client.snapshot.results.reversed())
    }

    var body: some View {
        NavigationView {
            List {
                if items.isEmpty {
                    Text("Chưa có ván nào").foregroundStyle(.secondary)
                }
                ForEach(items) { r in
                    HStack(spacing: 10) {
                        HStack(spacing: 5) {
                            ForEach(r.dice.indices, id: \.self) { i in
                                DiceFaceView(value: r.dice[i], size: 26)
                            }
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Tổng \(r.total)")
                                .font(.subheadline).bold()
                            Text(shortClock(r.time))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(r.result)
                            .font(.headline)
                            .foregroundStyle(resultColor(r.result))
                    }
                    .padding(.vertical, 4)
                }
            }
            .listStyle(.plain)
            .navigationTitle("Lịch sử (\(client.snapshot.results.count))")
        }
    }
}
