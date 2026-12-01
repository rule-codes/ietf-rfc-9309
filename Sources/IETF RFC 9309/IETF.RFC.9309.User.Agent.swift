public import IETF_RFC

extension IETF.RFC.`9309`.User {
    /// The value of a user-agent line: a product token such as `ExampleBot`, or `*` for every
    /// crawler (RFC 9309, section 2.2.1). The value is kept as written.
    public struct Agent: Sendable, Hashable {
        public let value: String

        /// Makes a user agent. It must not be empty, must not contain a line break or `#`, and
        /// must not start or end with a space or tab.
        public init(_ value: String) throws(Error) {
            guard !value.isEmpty, IETF.RFC.`9309`.Text.isValue(value) else { throw .invalid(value) }
            self.value = value
        }
    }
}

extension IETF.RFC.`9309`.User.Agent {
    /// The product token the value names, lowercased: `*`, or its leading run of letters, `_`
    /// and `-`. A value such as `ExampleBot/1.0` names `examplebot`.
    var productToken: String? {
        if value == "*" { return "*" }
        var token: [UInt8] = []
        for byte in value.utf8 {
            let lower = byte >= 0x41 && byte <= 0x5A ? byte + 0x20 : byte
            guard (lower >= 0x61 && lower <= 0x7A) || lower == 0x5F || lower == 0x2D else { break }
            token.append(lower)
        }
        return token.isEmpty ? nil : String(decoding: token, as: UTF8.self)
    }
}
