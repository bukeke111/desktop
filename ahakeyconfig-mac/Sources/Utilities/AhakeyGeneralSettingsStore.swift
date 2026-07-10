import Foundation

enum AhakeyGeneralSettingsStore {
    static let agentAPIKeyKey = "ahakey.general.agentAPIKey"

    static var agentAPIKey: String {
        UserDefaults.standard.string(forKey: agentAPIKeyKey) ?? ""
    }

    static func setAgentAPIKey(_ value: String) {
        UserDefaults.standard.set(value.trimmingCharacters(in: .whitespacesAndNewlines), forKey: agentAPIKeyKey)
    }

    static var maskedAgentAPIKey: String {
        let key = agentAPIKey
        guard !key.isEmpty else { return "未配置" }
        if key.count <= 8 { return String(repeating: "•", count: key.count) }
        return "\(key.prefix(7))••••\(key.suffix(4))"
    }
}
