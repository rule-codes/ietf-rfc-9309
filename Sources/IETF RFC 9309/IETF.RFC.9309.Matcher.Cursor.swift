extension IETF.RFC.`9309`.Matcher {
    struct Cursor {
        var bytes: String.UTF8View.Iterator
        let pattern: Bool
        var first: UInt8 = 0
        var second: UInt8 = 0
        var queued = 0

        init(_ source: String.UTF8View, pattern: Bool) {
            self.bytes = source.makeIterator()
            self.pattern = pattern
        }
    }
}

extension IETF.RFC.`9309`.Matcher.Cursor {
    mutating func next() -> UInt8? {
        if queued == 2 {
            queued = 1
            return first
        }
        if queued == 1 {
            queued = 0
            return second
        }
        guard let byte = bytes.next() else { return nil }
        if byte == IETF.RFC.`9309`.Matcher.percent {
            var rest = bytes
            if let high = Self.hex(rest.next()), let low = Self.hex(rest.next()) {
                bytes = rest
                let value = high << 4 | low
                return Self.isUnreserved(value) ? value : encode(value)
            }
        }
        if byte == IETF.RFC.`9309`.Matcher.wildcard {
            return pattern ? byte : encode(byte)
        }
        if byte == IETF.RFC.`9309`.Matcher.dollar {
            var rest = bytes
            return pattern && rest.next() == nil ? nil : encode(byte)
        }
        if Self.isUnreserved(byte) || Self.isReserved(byte) { return byte }
        return encode(byte)
    }

    private mutating func encode(_ byte: UInt8) -> UInt8? {
        first = Self.digit(byte >> 4)
        second = Self.digit(byte)
        queued = 2
        return IETF.RFC.`9309`.Matcher.percent
    }

    private static func digit(_ byte: UInt8) -> UInt8 {
        let value = byte & 0x0F
        return value < 10 ? 0x30 + value : 0x37 + value
    }

    private static func hex(_ byte: UInt8?) -> UInt8? {
        guard let byte else { return nil }
        if byte >= 0x30, byte <= 0x39 { return byte - 0x30 }
        if byte >= 0x41, byte <= 0x46 { return byte - 0x37 }
        if byte >= 0x61, byte <= 0x66 { return byte - 0x57 }
        return nil
    }

    private static func isUnreserved(_ byte: UInt8) -> Bool {
        switch byte {
        case 0x41...0x5A, 0x61...0x7A, 0x30...0x39, 0x2D, 0x2E, 0x5F, 0x7E: true
        default: false
        }
    }

    private static func isReserved(_ byte: UInt8) -> Bool {
        switch byte {
        case 0x21, 0x23, 0x24, 0x26...0x2C, 0x2F, 0x3A, 0x3B, 0x3D, 0x3F, 0x40, 0x5B, 0x5D: true
        default: false
        }
    }
}
