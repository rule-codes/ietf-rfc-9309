extension IETF.RFC.`9309`.Text {
    /// The keys RFC 9309 defines, matched in any case.
    enum Key {
        case userAgent
        case allow
        case disallow
    }
}

extension IETF.RFC.`9309`.Text.Key {
    init?(_ name: some Swift.StringProtocol) {
        switch IETF.RFC.`9309`.Text.lowercased(name) {
        case "user-agent": self = .userAgent

        case "allow": self = .allow

        case "disallow": self = .disallow

        default: return nil
        }
    }
}
