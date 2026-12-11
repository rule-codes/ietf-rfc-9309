public import IETF_RFC

extension IETF.RFC.`9309`.User {
    @frozen public struct Agent: Sendable, Hashable {
        public let value: String

        public init(_ value: String) throws(Error) {
            guard !value.isEmpty, IETF.RFC.`9309`.Text.isValue(value) else { throw .invalid(value) }
            self.value = value
        }
    }
}

extension IETF.RFC.`9309`.User.Agent {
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
