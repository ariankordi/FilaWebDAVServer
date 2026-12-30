@testable import FilaRemote
import Foundation
import Testing

/// Covers shares without authentication and read-only shares.
struct ShareModeTests {
    private func start(
        _ scratch: Scratch, requiresAuthentication: Bool = false, isReadOnly: Bool,
    ) async throws -> (server: WebDAVServer, base: URL) {
        let server = WebDAVServer(service: LocalService())
        try server.start(.init(
            port: 0, username: "", password: "", root: scratch.root, advertisesBonjour: false,
            requiresAuthentication: requiresAuthentication, isReadOnly: isReadOnly,
        ))
        for _ in 0 ..< 100 {
            if case let .running(port) = server.status { return (server, URL(string: "http://127.0.0.1:\(port)")!) }
            try await Task.sleep(nanoseconds: 50_000_000)
        }
        throw URLError(.cannotConnectToHost)
    }

    private func send(_ method: String, _ url: URL, headers: [String: String] = [:], body: Data? = nil) async throws -> (Int, Data) {
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.httpBody = body
        for (name, value) in headers { request.setValue(value, forHTTPHeaderField: name) }
        let (data, response) = try await URLSession(configuration: .ephemeral).data(for: request)
        return ((response as! HTTPURLResponse).statusCode, data)
    }

    @Test
    func readOnlyShareServesFilesAndRefusesEveryChange() async throws {
        let scratch = Scratch()
        scratch.file("kept.txt", contents: "original")
        let (server, base) = try await start(scratch, isReadOnly: true)
        defer { server.stop() }
        let kept = base.appendingPathComponent("kept.txt"), other = base.appendingPathComponent("other")

        let read = try await send("GET", kept)
        #expect(read.0 == 200 && read.1 == Data("original".utf8))
        #expect(try await send("PROPFIND", base, headers: ["Depth": "1"]).0 == 207)

        #expect(try await send("PUT", kept, body: Data("changed".utf8)).0 == 403)
        #expect(try await send("DELETE", kept).0 == 403)
        #expect(try await send("MKCOL", other).0 == 403)
        for method in ["MOVE", "COPY"] {
            #expect(try await send(method, kept, headers: ["Destination": other.absoluteString]).0 == 403)
        }
        #expect(scratch.contents("kept.txt") == "original")
        #expect(try FileManager.default.contentsOfDirectory(atPath: scratch.root) == ["kept.txt"])
    }

    @Test
    func writableShareWithoutAuthenticationAcceptsChanges() async throws {
        let scratch = Scratch()
        let (server, base) = try await start(scratch, isReadOnly: false)
        defer { server.stop() }
        #expect(try await send("PUT", base.appendingPathComponent("new.txt"), body: Data("new".utf8)).0 == 201)
        #expect(scratch.contents("new.txt") == "new")
    }

    @Test
    func authenticationStillNeedsAPassword() {
        #expect(throws: WebDAVServer.StartFailure.passwordRequired) {
            try WebDAVServer(service: LocalService()).start(.init(port: 0, username: "", password: "", root: "/"))
        }
    }
}
