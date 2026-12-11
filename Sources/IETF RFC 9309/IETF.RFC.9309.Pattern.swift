public import IETF_RFC

extension IETF.RFC.`9309` {
    @frozen public struct Pattern: Sendable, Hashable {
        public let value: String

        public init(_ value: String) throws(Error) {
            guard IETF.RFC.`9309`.Text.isValue(value) else { throw .invalid(value) }
            self.value = value
        }
    }
}
