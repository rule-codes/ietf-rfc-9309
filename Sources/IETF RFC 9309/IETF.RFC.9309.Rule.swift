public import IETF_RFC

extension IETF.RFC.`9309` {
    /// An `allow` or `disallow` line: a kind and a path pattern (RFC 9309, section 2.2.2).
    public struct Rule: Sendable, Hashable {
        public let kind: Kind
        public let pattern: IETF.RFC.`9309`.Pattern

        public init(_ kind: Kind, _ pattern: IETF.RFC.`9309`.Pattern) {
            self.kind = kind
            self.pattern = pattern
        }
    }
}

extension IETF.RFC.`9309`.Rule {
    public static func allow(_ pattern: IETF.RFC.`9309`.Pattern) -> Self {
        Self(.allow, pattern)
    }

    public static func disallow(_ pattern: IETF.RFC.`9309`.Pattern) -> Self {
        Self(.disallow, pattern)
    }
}
