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
    var hasProductToken: Bool {
        var bytes = value.utf8.makeIterator()
        return value == "*" || Self.tokenByte(bytes.next()) != nil
    }

    func hasSameProductToken(as other: Self) -> Bool {
        if value == "*" || other.value == "*" { return value == other.value }
        var left = value.utf8.makeIterator()
        var right = other.value.utf8.makeIterator()
        var count = 0
        while true {
            let byte = Self.tokenByte(left.next())
            guard byte == Self.tokenByte(right.next()) else { return false }
            guard byte != nil else { return count > 0 }
            count += 1
        }
    }

    private static func tokenByte(_ byte: UInt8?) -> UInt8? {
        guard let byte else { return nil }
        let lower = byte >= 0x41 && byte <= 0x5A ? byte + 0x20 : byte
        return (lower >= 0x61 && lower <= 0x7A) || lower == 0x5F || lower == 0x2D ? lower : nil
    }
}
