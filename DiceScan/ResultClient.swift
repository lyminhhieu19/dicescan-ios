import Foundation

final class ResultClient: ObservableObject {
    @Published var snapshot = SessionSnapshot()
    @Published var connected = false

    private var timer: Timer?
    private let url = URL(string: "http://127.0.0.1:8765/state")!
    private let session: URLSession
    private var inFlight = false

    init() {
        let cfg = URLSessionConfiguration.ephemeral
        cfg.timeoutIntervalForRequest = 0.8
        cfg.timeoutIntervalForResource = 0.8
        cfg.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        session = URLSession(configuration: cfg)
    }

    func start() {
        if timer != nil { return }
        let t = Timer(timeInterval: 0.6, repeats: true) { [weak self] _ in
            self?.poll()
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
        poll()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func poll() {
        if inFlight { return }
        inFlight = true
        session.dataTask(with: url) { [weak self] data, _, _ in
            guard let self = self else { return }
            var snap: SessionSnapshot?
            if let data = data, !data.isEmpty {
                snap = try? JSONDecoder().decode(SessionSnapshot.self, from: data)
            }
            DispatchQueue.main.async {
                self.inFlight = false
                if let s = snap {
                    self.snapshot = s
                    self.connected = true
                } else {
                    self.connected = false
                }
            }
        }.resume()
    }
}
