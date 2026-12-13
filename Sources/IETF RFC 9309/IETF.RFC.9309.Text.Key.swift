extension IETF.RFC.`9309`.Text {
    enum Key {
        case userAgent
        case allowed
        case forbidden
    }
}

extension IETF.RFC.`9309`.Text.Key {
    init?(_ name: some Swift.StringProtocol) {
        if IETF.RFC.`9309`.Text.matches(name, folded: "user-agent") {
            self = .userAgent
        } else if IETF.RFC.`9309`.Text.matches(name, folded: "allow") {
            self = .allowed
        } else if IETF.RFC.`9309`.Text.matches(name, folded: "disallow") {
            self = .forbidden
        } else {
            return nil
        }
    }
}
