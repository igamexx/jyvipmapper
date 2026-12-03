import SwiftUI
import Network
import Foundation

struct ContentView: View {
    @StateObject private var server = MockServerManager()
    @State private var logText = ""

    var body: some View {
        VStack(spacing: 16) {
            Text("JY VIP Mapper")
                .font(.title2)
                .fontWeight(.bold)

            Text(server.isRunning ? "Server: RUNNING on :1203" : "Server: STOPPED")
                .foregroundColor(server.isRunning ? .green : .red)
                .font(.system(.body, design: .monospaced))

            Button(action: {
                server.toggle()
            }) {
                Text(server.isRunning ? "STOP" : "START")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 12)
                    .background(server.isRunning ? Color.red : Color.blue)
                    .cornerRadius(8)
            }

            ScrollView {
                Text(server.log)
                    .font(.system(.caption, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
            }
            .frame(maxHeight: 200)
            .background(Color(.systemGray6))
            .cornerRadius(8)

            Text("ldysdaemon -> 127.0.0.1:1203 -> VIP")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

class MockServerManager: ObservableObject {
    @Published var isRunning = false
    @Published var log = ""
    private var listener: NWListener?
    private let queue = DispatchQueue.global(qos: .background)
    private var requestCount = 0

    func toggle() {
        if isRunning {
            stop()
        } else {
            start()
        }
    }

    func start() {
        do {
            let params = NWParameters.tcp
            let port = NWEndpoint.Port(rawValue: 1203)!
            listener = try NWListener(using: params, on: port)
            listener?.newConnectionHandler = { [weak self] conn in
                self?.handle(conn: conn)
            }
            listener?.start(queue: queue)
            DispatchQueue.main.async {
                self.isRunning = true
                self.log += "[+] Server started on :1203\n"
            }
        } catch {
            DispatchQueue.main.async {
                self.log += "[-] Error: \(error.localizedDescription)\n"
            }
        }
    }

    func stop() {
        listener?.cancel()
        listener = nil
        DispatchQueue.main.async {
            self.isRunning = false
            self.log += "[+] Server stopped\n"
        }
    }

    private func handle(conn: NWConnection) {
        conn.start(queue: queue)
        conn.receive(minimumIncompleteLength: 1, maximumLength: 65536) { [weak self] data, _, _, _ in
            if let data = data, !data.isEmpty {
                let reqStr = String(data: data, encoding: .utf8) ?? ""
                let resp = self?.makeResponse(for: reqStr) ?? Data()
                conn.send(content: resp, completion: .contentProcessed { _ in
                    conn.cancel()
                })
                DispatchQueue.main.async {
                    self?.requestCount += 1
                    let path = reqStr.split(separator: " ").dropFirst().first.map(String.init) ?? "?"
                    self?.log += "[\(self?.requestCount ?? 0)] \(reqStr.split(separator: " ").first ?? "?") \(path)\n"
                }
            } else {
                conn.cancel()
            }
        }
    }

    private func makeResponse(for request: String) -> Data {
        let body: String
        if request.contains("POST") {
            body = "{\"status\":\"success\",\"code\":200,\"msg\":\"ok\",\"userType\":\"VIP\",\"expireTime\":\"2099-12-31 23:59:59\",\"loginToken\":\"fake_token_123456\",\"username\":\"VIP_USER\",\"userId\":\"1\",\"vipLevel\":99}"
        } else if request.contains("/v3/") {
            body = "{\"has_update\":false}"
        } else if request.contains("/v2/") {
            body = "{\"message\":\"activated\"}"
        } else {
            body = "{\"ok\":1}"
        }
        let header = "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: \(body.utf8.count)\r\nConnection: close\r\n\r\n"
        return (header + body).data(using: .utf8) ?? Data()
    }
}