public import IETF_RFC

extension IETF.RFC.`9309` {
    @frozen public struct Rule: Sendable, Hashable {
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
        Self(.allowed, pattern)
    }

    public static func disallow(_ pattern: IETF.RFC.`9309`.Pattern) -> Self {
        Self(.forbidden, pattern)
    }
}
