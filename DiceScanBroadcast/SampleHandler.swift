import ReplayKit
import CoreMedia
import Foundation
import UserNotifications

class SampleHandler: RPBroadcastSampleHandler {
    private let scanQueue = DispatchQueue(label: "com.zaka.dicescan.broadcast.scan")
    private let scanner = FrameScanner()
    private let store = SessionStore.shared
    private let flagLock = NSLock()

    private var _busy = false
    private var lastScan: Date = .distantPast

    private var busy: Bool {
        get {
            flagLock.lock()
            defer { flagLock.unlock() }
            return _busy
        }
        set {
            flagLock.lock()
            _busy = newValue
            flagLock.unlock()
        }
    }

    override func broadcastStarted(withSetupInfo setupInfo: [String: NSObject]?) {
        store.begin()
        ResultServer.shared.start(store: store)
    }

    override func broadcastPaused() {}

    override func broadcastResumed() {}

    override func broadcastFinished() {
        store.end()
        ResultServer.shared.stop()
    }

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer, with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video else { return }
        if busy { return }

        let now = Date()
        if now.timeIntervalSince(lastScan) < 0.33 { return }
        lastScan = now

        guard let image = scanner.cgImage(from: sampleBuffer) else { return }

        busy = true
        scanQueue.async { [weak self] in
            guard let self = self else { return }
            let det = self.scanner.detect(cgImage: image)
            let added = self.store.handle(detection: det)
            self.busy = false
            if let r = added {
                self.notify(r)
            }
        }
    }

    private func notify(_ r: DiceResult) {
        let content = UNMutableNotificationContent()
        content.title = "🎲 \(r.result) — \(r.diceText) (tổng \(r.total))"
        content.body = "DiceScan đã ghi vào lịch sử"
        content.sound = .default
        let req = UNNotificationRequest(identifier: r.id, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(req, withCompletionHandler: nil)
    }
}
