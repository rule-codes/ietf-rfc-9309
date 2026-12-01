extension IETF.RFC.`9309` {
    /// Byte-level checks shared by the value types and the parser.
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

    /// A value can be written on one line and read back unchanged.
    static func isValue(_ string: String) -> Bool {
        let bytes = Array(string.utf8)
        if let first = bytes.first, isWhitespace(first) { return false }
        if let last = bytes.last, isWhitespace(last) { return false }
        return !bytes.contains { $0 == lineFeed || $0 == carriageReturn || $0 == numberSign }
    }

    static func isRecordName(_ string: String) -> Bool {
        guard !string.isEmpty else { return false }
        let forbidden: [UInt8] = [space, tab, lineFeed, carriageReturn, numberSign, colon]
        guard !string.utf8.contains(where: forbidden.contains) else { return false }
        return Key(string) == nil
    }

    /// Lowercases ASCII letters only.
    static func lowercased(_ string: some Swift.StringProtocol) -> String {
        String(decoding: string.utf8.map { $0 >= 0x41 && $0 <= 0x5A ? $0 + 0x20 : $0 }, as: UTF8.self)
    }
}
