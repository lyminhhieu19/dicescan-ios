import Foundation

final class SessionStore {
    static let shared = SessionStore()

    private let lock = NSLock()
    private var results: [DiceResult] = []
    private var isRunning = false
    private var lastSeen: Date = .distantPast
    private var armed = true

    func begin() {
        lock.lock()
        results = []
        isRunning = true
        armed = true
        lastSeen = .distantPast
        lock.unlock()
    }

    func end() {
        lock.lock()
        isRunning = false
        lock.unlock()
    }

    func snapshot() -> SessionSnapshot {
        lock.lock()
        defer { lock.unlock() }
        var s = SessionSnapshot()
        s.running = isRunning
        s.results = results
        s.updated = Date()
        return s
    }

    /// Tra ve ban ghi moi neu vua xac nhan duoc mot van moi.
    func handle(detection: DiceDetection?) -> DiceResult? {
        lock.lock()
        defer { lock.unlock() }

        let now = Date()
        guard let d = detection else {
            // bang ket qua bien mat -> cho phep nhan van tiep theo
            if now.timeIntervalSince(lastSeen) > 1.5 {
                armed = true
            }
            return nil
        }

        lastSeen = now
        if !armed { return nil }
        armed = false

        // chong trung: cung ket qua trong 12 giay thi coi la cung mot van
        if let last = results.last,
           last.dice == d.dice,
           now.timeIntervalSince(last.time) < 12 {
            return nil
        }

        let r = DiceResult(
            id: UUID().uuidString,
            time: now,
            dice: d.dice,
            total: d.total,
            triple: d.triple,
            result: d.result
        )
        results.append(r)
        if results.count > 600 {
            results.removeFirst(results.count - 600)
        }
        return r
    }
}
