public import IETF_RFC
public import IETF_RFC_3986

extension IETF.RFC.`9309` {
    @frozen public struct Path: Sendable, Hashable {
        public let value: String

        public init(_ value: String) throws(Error) {
            guard value.utf8.first == IETF.RFC.`9309`.Text.slash else { throw .relative(value) }
            guard IETF.RFC.`9309`.Text.isValue(value) else { throw .invalid(value) }
            self.value = value
        }
    }
}

extension IETF.RFC.`9309`.Path {
    public init(_ uri: IETF.RFC.`3986`.URI) throws(Error) {
        let path = uri.path?.description ?? ""
        let value = (path.isEmpty ? "/" : path) + (uri.query.map { "?\($0.description)" } ?? "")
        guard value.utf8.first == IETF.RFC.`9309`.Text.slash else { throw .relative(value) }
        guard IETF.RFC.`9309`.Text.isValue(value) else { throw .invalid(value) }
        self.value = value
    }
}
