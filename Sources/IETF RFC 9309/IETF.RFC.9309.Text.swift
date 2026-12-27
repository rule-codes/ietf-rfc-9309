extension IETF.RFC.`9309` {
    enum Text {}
}

extension IETF.RFC.`9309`.Text {
    static let space: UInt8 = 0x20
    static let tab: UInt8 = 0x09
    static let lineFeed: UInt8 = 0x0A
    static let carriageReturn: UInt8 = 0x0D
    static let numberSign: UInt8 = 0x23
    static let colon: UInt8 = 0x3A
    static let slash: UInt8 = 0x2F

    static func isWhitespace(_ byte: UInt8) -> Bool {
        byte == space || byte == tab
    }

    static func isLineEnd(_ byte: UInt8) -> Bool {
        byte == lineFeed || byte == carriageReturn
    }

    static func isValue(_ string: String) -> Bool {
        let bytes = string.utf8
        if let first = bytes.first, isWhitespace(first) { return false }
        if let last = bytes.last, isWhitespace(last) { return false }
        return !bytes.contains { $0 == lineFeed || $0 == carriageReturn || $0 == numberSign }
    }

    static func isRecordName(_ string: String) -> Bool {
        guard !string.isEmpty else { return false }
        guard !string.utf8.contains(where: { isWhitespace($0) || $0 == lineFeed || $0 == carriageReturn || $0 == numberSign || $0 == colon }) else {
            return false
        }
        return Key(string) == nil
    }

    static func matches(_ string: some Swift.StringProtocol, folded: String) -> Bool {
        string.utf8.elementsEqual(folded.utf8) { byte, lower in
            (byte >= 0x41 && byte <= 0x5A ? byte + 0x20 : byte) == lower
        }
    }
}
