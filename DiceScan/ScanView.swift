import SwiftUI
import UIKit
import UserNotifications

struct ScanView: View {
    @ObservedObject var client: ResultClient
    @State private var notifGranted = false

    private var running: Bool { client.connected && client.snapshot.running }
    private var results: [DiceResult] { client.snapshot.results }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                header
                startCard
                lastResultCard
                statsRow
                stepsCard
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .background(Color(UIColor.systemGroupedBackground))
        .onAppear { refreshNotif() }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("DiceScan").font(.largeTitle.bold())
                Text("Quét bàn Sic Bo trên màn hình").font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            HStack(spacing: 6) {
                Circle()
                    .fill(running ? Color.green : Color.gray)
                    .frame(width: 10, height: 10)
                Text(running ? "Đang quét" : "Chưa quét")
                    .font(.caption).bold()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color(UIColor.secondarySystemGroupedBackground), in: Capsule())
        }
        .padding(.top, 14)
    }

    private var startCard: some View {
        VStack(spacing: 12) {
            BroadcastPickerView(preferredExtension: "com.zaka.dicescan.broadcast")
                .frame(width: 72, height: 72)

            Text("Bấm nút tròn ở trên → chọn **DiceScan Broadcast** → **Bắt đầu phát**")
                .font(.footnote)
                .multilineTextAlignment(.center)

            Text("Sau đó mở tab **Xem live** (hoặc Safari) để xem live ok365 — kết quả tự hiện lên.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button {
                requestNotif()
            } label: {
                Label(notifGranted ? "Thông báo: đã bật" : "Bật thông báo kết quả", systemImage: "bell.badge")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(notifGranted)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private var lastResultCard: some View {
        VStack(spacing: 10) {
            if let last = results.last {
                HStack(spacing: 12) {
                    ForEach(last.dice.indices, id: \.self) { i in
                        DiceFaceView(value: last.dice[i], size: 52)
                    }
                }
                Text("Tổng \(last.total)")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Text(last.result)
                    .font(.system(size: 46, weight: .heavy))
                    .foregroundStyle(resultColor(last.result))
                Text(shortClock(last.time))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("Chưa có kết quả")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Text("Khi bàn ra kết quả, nó sẽ hiện ở đây.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private var statsRow: some View {
        let total = results.count
        let tai = results.filter { $0.result == "Tài" }.count
        let xiu = results.filter { $0.result == "Xỉu" }.count
        let ba = results.filter { $0.result == "Bộ ba" }.count
        return HStack(spacing: 10) {
            statBox("Ván", "\(total)", .primary)
            statBox("Tài", "\(tai)", .green)
            statBox("Xỉu", "\(xiu)", .red)
            statBox("Bộ ba", "\(ba)", .orange)
        }
    }

    private func statBox(_ title: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.title2.bold()).foregroundStyle(color)
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private var stepsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Cách dùng").font(.headline)
            Text("1. Mở app → bấm nút tròn → chọn DiceScan Broadcast → Bắt đầu phát.")
            Text("2. Chuyển sang tab Xem live (hoặc Safari) và vào live ok365 như bình thường.")
            Text("3. Cuối mỗi ván, khi bàn hiện 3 con xúc xắc + Tài/Xỉu, app tự đọc và ghi lại.")
            Text("4. Kết quả hiện trong tab này, tab Lịch sử, và popup thông báo nếu đã bật.")
            Text("Lưu ý: app chỉ đọc bảng kết quả hiện trên màn hình, không can thiệp vào web.")
        }
        .font(.footnote)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private func refreshNotif() {
        UNUserNotificationCenter.current().getNotificationSettings { s in
            let ok = (s.authorizationStatus == .authorized || s.authorizationStatus == .provisional)
            DispatchQueue.main.async { notifGranted = ok }
        }
    }

    private func requestNotif() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            DispatchQueue.main.async { notifGranted = granted }
        }
    }
}
