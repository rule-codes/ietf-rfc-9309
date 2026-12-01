public import IETF_RFC

extension IETF.RFC.`9309` {
    /// The path pattern of an `allow` or `disallow` rule, as written (RFC 9309, section 2.2.2).
    ///
    /// `*` matches any run of octets and a `$` at the end anchors the match to the end of the
    /// path (section 2.2.3). An empty pattern matches nothing, and a pattern that does not start
    /// with `/` or `*` can match no path.
    public struct Pattern: Sendable, Hashable {
        public let value: String

        /// Makes a pattern. It must not contain a line break or `#`, and must not start or end
        /// with a space or tab.
        public init(_ value: String) throws(Error) {
            guard IETF.RFC.`9309`.Text.isValue(value) else { throw .invalid(value) }
            self.value = value
        }
    }
}
