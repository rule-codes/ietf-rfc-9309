extension IETF.RFC.`9309`.Matcher {
    struct Cursor {
        let source: String.UTF8View
        let end: Int
        let pattern: Bool
        var position = 0
        var first: UInt8 = 0
        var second: UInt8 = 0
        var queued = 0

        init(_ source: String.UTF8View, end: Int, pattern: Bool) {
            self.source = source
            self.end = end
            self.pattern = pattern
        }

        mutating func next() -> UInt8? {
            if queued == 2 {
                queued = 1
                return first
            }
            if queued == 1 {
                queued = 0
                return second
            }
            guard position < end else { return nil }
            let byte = octet(position)
            if byte == IETF.RFC.`9309`.Matcher.percent, position + 2 < end,
                let high = Self.hex(octet(position + 1)), let low = Self.hex(octet(position + 2))
            {
                position += 3
                let value = high << 4 | low
                return Self.isUnreserved(value) ? value : encode(value)
            }
            position += 1
            if byte == IETF.RFC.`9309`.Matcher.wildcard {
                return pattern ? byte : encode(byte)
            }
            if byte == IETF.RFC.`9309`.Matcher.dollar { return encode(byte) }
            if Self.isUnreserved(byte) || Self.isReserved(byte) { return byte }
            return encode(byte)
        }

        private func octet(_ offset: Int) -> UInt8 {
            source[source.index(source.startIndex, offsetBy: offset)]
        }

        private mutating func encode(_ byte: UInt8) -> UInt8 {
            first = Self.digit(byte >> 4)
            second = Self.digit(byte & 0x0F)
            queued = 2
            return IETF.RFC.`9309`.Matcher.percent
        }

        private static func digit(_ value: UInt8) -> UInt8 {
            value < 10 ? 0x30 + value : 0x41 + value - 10
        }

        private static func hex(_ byte: UInt8) -> UInt8? {
            switch byte {
            case 0x30...0x39: byte - 0x30
            case 0x41...0x46: byte - 0x41 + 10
            case 0x61...0x66: byte - 0x61 + 10
            default: nil
            }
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
}
