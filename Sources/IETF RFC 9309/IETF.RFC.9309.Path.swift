public import IETF_RFC
public import IETF_RFC_3986

extension IETF.RFC.`9309` {
    /// The part of a URI that rules are matched against: its path and query, such as `/a/b?c=d`
    /// (RFC 9309, section 2.2.2).
    public struct Path: Sendable, Hashable {
        public let value: String

        /// Makes a path. It must start with `/` and must not contain a line break or `#`.
        public init(_ value: String) throws(Error) {
            guard value.utf8.first == IETF.RFC.`9309`.Text.slash else { throw .relative(value) }
            guard IETF.RFC.`9309`.Text.isValue(value) else { throw .invalid(value) }
            self.value = value
        }
    }
}

extension IETF.RFC.`9309`.Path {
    /// The path and query of a URI. A URI with an empty path gives `/`; its fragment is not used.
    public init(_ uri: IETF.RFC.`3986`.URI) throws(Error) {
        let path = uri.path?.description ?? ""
        let value = (path.isEmpty ? "/" : path) + (uri.query.map { "?\($0.description)" } ?? "")
        guard value.utf8.first == IETF.RFC.`9309`.Text.slash else { throw .relative(value) }
        guard IETF.RFC.`9309`.Text.isValue(value) else { throw .invalid(value) }
        self.value = value
    }
}
