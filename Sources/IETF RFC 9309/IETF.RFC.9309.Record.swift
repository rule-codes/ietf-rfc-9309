public import IETF_RFC
public import IETF_RFC_3986

extension IETF.RFC.`9309` {
    /// A line that is not part of the protocol, such as `Sitemap` (RFC 9309, section 2.2.4).
    ///
    /// Such a record never ends a group, so the file keeps records apart from its groups.
    public struct Record: Sendable, Hashable {
        /// The key, as written.
        public let name: String
        public let value: String

        /// Makes a record. The name must not be empty, must not contain a space, tab, `:`,
        /// `#` or line break, and must not be `user-agent`, `allow` or `disallow` in any case.
        /// The value must not contain a line break or `#`, and must not start or end with a
        /// space or tab.
        public init(name: String, value: String) throws(Error) {
            guard IETF.RFC.`9309`.Text.isRecordName(name) else { throw .invalidName(name) }
            guard IETF.RFC.`9309`.Text.isValue(value) else { throw .invalidValue(value) }
            self.name = name
            self.value = value
        }
    }
}

extension IETF.RFC.`9309`.Record {
    /// A `Sitemap` record. A URI with a fragment is refused as `invalidValue`.
    public static func sitemap(_ uri: IETF.RFC.`3986`.URI) throws(Error) -> Self {
        try Self(name: "Sitemap", value: uri.value)
    }

    /// True when the name is `sitemap` in any case.
    public var isSitemap: Bool {
        IETF.RFC.`9309`.Text.lowercased(name) == "sitemap"
    }
}
