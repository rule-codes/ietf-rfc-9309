public import IETF_RFC
public import IETF_RFC_3986

extension IETF.RFC.`9309` {
    @frozen public struct Record: Sendable, Hashable {
        public let name: String
        public let value: String

        public init(name: String, value: String) throws(Error) {
            guard IETF.RFC.`9309`.Text.isRecordName(name) else { throw .invalidName(name) }
            guard IETF.RFC.`9309`.Text.isValue(value) else { throw .invalidValue(value) }
            self.name = name
            self.value = value
        }
    }
}

extension IETF.RFC.`9309`.Record {
    public static func sitemap(_ uri: IETF.RFC.`3986`.URI) throws(Error) -> Self {
        try Self(name: "Sitemap", value: uri.value)
    }

    public var isSitemap: Bool {
        IETF.RFC.`9309`.Text.matches(name, folded: "sitemap")
    }
}
