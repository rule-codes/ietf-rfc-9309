extension IETF.RFC.`9309` {
    struct Matcher {
        let octets: [UInt8]
        let anchored: Bool

        init(_ pattern: IETF.RFC.`9309`.Pattern) {
            var bytes = Array(pattern.value.utf8)
            let anchored = bytes.last == IETF.RFC.`9309`.Matcher.dollar
            if anchored { bytes.removeLast() }
            self.anchored = anchored
            self.octets = IETF.RFC.`9309`.Matcher.normalize(bytes, pattern: true)
        }
    }
}

extension IETF.RFC.`9309`.Matcher {
    static let wildcard: UInt8 = 0x2A
    static let dollar: UInt8 = 0x24
    static let percent: UInt8 = 0x25

    var specificity: Int {
        octets.count + (anchored ? 1 : 0)
    }

    func matches(_ path: [UInt8]) -> Bool {
        guard !octets.isEmpty || anchored else { return false }
        return Self.glob(anchored ? octets : octets + [Self.wildcard], path)
    }

    static func normalized(_ path: IETF.RFC.`9309`.Path) -> [UInt8] {
        normalize(Array(path.value.utf8), pattern: false)
    }
}

extension IETF.RFC.`9309`.Matcher {
    private static func glob(_ pattern: [UInt8], _ path: [UInt8]) -> Bool {
        var p = pattern.startIndex
        var s = path.startIndex
        var star: Int? = nil
        var mark = path.startIndex
        while s < path.endIndex {
            if p < pattern.endIndex, pattern[p] == wildcard {
                star = p
                mark = s
                p += 1
            } else if p < pattern.endIndex, pattern[p] == path[s] {
                p += 1
                s += 1
            } else if let star {
                p = star + 1
                mark += 1
                s = mark
            } else {
                return false
            }
        }
        while p < pattern.endIndex, pattern[p] == wildcard { p += 1 }
        return p == pattern.endIndex
    }

    private static func normalize(_ bytes: [UInt8], pattern: Bool) -> [UInt8] {
        var result: [UInt8] = []
        result.reserveCapacity(bytes.count)
        var index = bytes.startIndex
        while index < bytes.endIndex {
            let byte = bytes[index]
            if byte == percent, index + 2 < bytes.endIndex,
                let high = hex(bytes[index + 1]), let low = hex(bytes[index + 2])
            {
                let value = high << 4 | low
                if isUnreserved(value) {
                    result.append(value)
                } else {
                    encode(value, into: &result)
                }
                index += 3
                continue
            }
            if byte == wildcard {
                if pattern { result.append(wildcard) } else { encode(byte, into: &result) }
            } else if byte == dollar {
                encode(byte, into: &result)
            } else if isUnreserved(byte) || isReserved(byte) {
                result.append(byte)
            } else {
                encode(byte, into: &result)
            }
            index += 1
        }
        return result
    }

    private static func encode(_ byte: UInt8, into result: inout [UInt8]) {
        let digits = Array("0123456789ABCDEF".utf8)
        result.append(percent)
        result.append(digits[Int(byte >> 4)])
        result.append(digits[Int(byte & 0x0F)])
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
        Array(":/?#[]@!$&'()*+,;=".utf8).contains(byte)
    }
}
