import Foundation

/// The "MCP server" switch in Settings. Off until the user turns it on.
enum MCPSetting {
    static let key = "MCPServerEnabled"

    /// The switch as it is saved now, read by the server process before every answer.
    ///
    /// `UserDefaults` isn't used because it lets launch arguments override what is saved, so a
    /// client could turn the server on by itself, and it can lag behind a change by the app.
    static var isOn: Bool {
        guard let app = Bundle.main.bundleIdentifier as CFString? else { return false }
        CFPreferencesSynchronize(app, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        let value = CFPreferencesCopyValue(key as CFString, app, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        return value as? Bool ?? false
    }

    /// What to paste into a client's configuration, pointing at this copy of Nen.
    static var configuration: String {
        let path = (Bundle.main.executableURL ?? URL(filePath: CommandLine.arguments[0])).resolvingSymlinksInPath().path
        return """
            {
              "mcpServers": {
                "nen": {
                  "command": \(String(decoding: JSONValue.string(path).line, as: UTF8.self)),
                  "args": ["mcp"]
                }
              }
            }
            """
    }
}
