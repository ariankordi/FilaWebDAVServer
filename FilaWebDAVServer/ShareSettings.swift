import Foundation

/// The share's saved settings. The property names are also the keys in UserDefaults,
/// so any of them can be set for one launch with an argument such as `-port 9000`.
struct ShareSettings: Equatable {
    static let passwordLength = 8
    /// Lowercase letters and digits, without the ones that are easily confused (i, l, o, 0, 1).
    static let passwordCharacters = Array("abcdefghjkmnpqrstuvwxyz23456789")

    var port = "8080"
    var requiresAuthentication = false
    var username = "webdav"
    var password = ""
    var isReadOnly = true
    /// Not shown in the interface.
    var rootPath = "/"

    enum Invalid: LocalizedError {
        case port, username, password

        var errorDescription: String? {
            switch self {
            case .port: "The port must be a number from 1024 to 65535."
            case .username: "The user name must not be empty or contain a colon."
            case .password: "Enter a password, or generate one."
            }
        }
    }

    func validatedPort() throws -> UInt16 {
        guard let number = UInt16(port), number >= 1024 else { throw Invalid.port }
        guard requiresAuthentication else { return number }
        guard !username.isEmpty, !username.contains(":") else { throw Invalid.username }
        guard !password.isEmpty else { throw Invalid.password }
        return number
    }

    static func randomPassword() -> String {
        String((0 ..< passwordLength).map { _ in passwordCharacters.randomElement()! })
    }

    static func load(from defaults: UserDefaults = .standard) -> ShareSettings {
        var settings = ShareSettings()
        defaults.register(defaults: [
            "port": settings.port, "requiresAuthentication": settings.requiresAuthentication,
            "username": settings.username, "password": settings.password,
            "isReadOnly": settings.isReadOnly, "rootPath": settings.rootPath,
        ])
        settings.port = defaults.string(forKey: "port")!
        settings.requiresAuthentication = defaults.bool(forKey: "requiresAuthentication")
        settings.username = defaults.string(forKey: "username")!
        settings.password = defaults.string(forKey: "password")!
        settings.isReadOnly = defaults.bool(forKey: "isReadOnly")
        settings.rootPath = defaults.string(forKey: "rootPath")!
        return settings
    }

    func save(to defaults: UserDefaults = .standard) {
        defaults.set(port, forKey: "port")
        defaults.set(requiresAuthentication, forKey: "requiresAuthentication")
        defaults.set(username, forKey: "username")
        defaults.set(password, forKey: "password")
        defaults.set(isReadOnly, forKey: "isReadOnly")
    }
}
