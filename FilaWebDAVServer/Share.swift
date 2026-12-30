import FilaRemote
import UIKit

/// Runs the WebDAV server and publishes its state to the interface.
@MainActor
final class Share: ObservableObject {
    @Published var settings = ShareSettings.load() { didSet { settings.save() } }
    @Published private(set) var status = WebDAVServer.Status.stopped
    @Published private(set) var log: [WebDAVServer.LogEntry] = []

    private let server = WebDAVServer(service: LocalFileService())

    init() {
        server.onChange = { [weak self] in Task { @MainActor in self?.refresh() } }
        server.note(Self.accessReport())
    }

    var isActive: Bool {
        switch status {
        case .starting, .running: true
        case .stopped, .failed: false
        }
    }

    var statusText: String {
        switch status {
        case .stopped: return "Stopped"
        case .starting: return "Starting…"
        case let .failed(reason): return "Failed: \(reason)"
        case let .running(port):
            let addresses = RemoteAddress.localAddresses().map { "http://\($0):\(port)" }
            return addresses.isEmpty ? "Running on port \(port), but there is no network" : addresses.joined(separator: "\n")
        }
    }

    func start() {
        do {
            try server.start(.init(
                port: settings.validatedPort(),
                username: settings.username,
                password: settings.password,
                root: settings.rootPath,
                advertisesBonjour: false,
                requiresAuthentication: settings.requiresAuthentication,
                isReadOnly: settings.isReadOnly
            ))
            server.note("Sharing \(settings.rootPath), \(settings.isReadOnly ? "read-only" : "WRITABLE"), "
                + (settings.requiresAuthentication ? "signing in as \(settings.username)." : "NO authentication."))
        } catch {
            server.note("Unable to start: \(error.localizedDescription)")
        }
    }

    func stop() { server.stop() }

    /// The system suspends the app in the background, which would leave clients hanging.
    func stopForBackground() {
        guard isActive else { return }
        server.note("Stopping, because the app left the screen.")
        stop()
    }

    private func refresh() {
        status = server.status
        log = server.log
        // Sleep would suspend the app and cut off transfers.
        UIApplication.shared.isIdleTimerDisabled = isActive
    }

    /// Reports whether this install escaped the sandbox, which decides what can be shared.
    private static func accessReport() -> String {
        let probe = "/private/var/mobile/Library"
        let access: String
        if let directory = opendir(probe) {
            closedir(directory)
            access = "readable"
        } else {
            access = "not readable (\(String(cString: strerror(errno))))"
        }
        return "Running as uid \(getuid()). \(probe) is \(access)."
    }
}
