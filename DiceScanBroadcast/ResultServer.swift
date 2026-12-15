import Foundation
import Network

/// Mo HTTP nho tren 127.0.0.1:8765 de app chinh doc ket qua dang quet.
/// Dung HTTP thay vi App Group de hop voi tai khoan Apple ID mien phi (khong can entitlement).
final class ResultServer {
    static let shared = ResultServer()

    private let queue = DispatchQueue(label: "com.zaka.dicescan.broadcast.server")
    private var listener: NWListener?
    private var provider: (() -> Data)?

    func start(store: SessionStore) {
        provider = { [weak store] in
            guard let store = store else { return Data("{}".utf8) }
            let snap = store.snapshot()
            return (try? JSONEncoder().encode(snap)) ?? Data("{}".utf8)
        }
        if listener != nil { return }

        let params = NWParameters.tcp
        params.allowLocalEndpointReuse = true
        guard let l = try? NWListener(using: params, on: 8765) else { return }
        l.newConnectionHandler = { [weak self] connection in
            self?.handle(connection)
        }
        l.start(queue: queue)
        listener = l
    }

    func stop() {
        listener?.cancel()
        listener = nil
    }

    private func handle(_ connection: NWConnection) {
        connection.start(queue: queue)
        connection.receive(minimumIncompleteLength: 1, maximumLength: 8192) { [weak self] _, _, _, _ in
            let body = self?.provider?() ?? Data("{}".utf8)
            let head = "HTTP/1.1 200 OK\r\n"
                + "Content-Type: application/json; charset=utf-8\r\n"
                + "Cache-Control: no-store\r\n"
                + "Content-Length: \(body.count)\r\n"
                + "Connection: close\r\n\r\n"
            var data = Data(head.utf8)
            data.append(body)
            connection.send(content: data, completion: .contentProcessed { _ in
                connection.cancel()
            })
        }
    }
}
