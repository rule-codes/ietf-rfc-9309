extension IETF.RFC.`9309`.Rule {
    public enum Kind: Sendable, Hashable, CaseIterable {
        case allow
        case disallow
    }
}
