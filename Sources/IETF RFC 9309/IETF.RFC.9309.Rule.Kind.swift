extension IETF.RFC.`9309`.Rule {
    @frozen public enum Kind: Sendable, Hashable, CaseIterable {
        case allowed
        case forbidden
    }
}
