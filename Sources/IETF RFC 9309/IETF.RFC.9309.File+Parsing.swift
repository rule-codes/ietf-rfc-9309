public import Cardinal
public import IETF_RFC

extension IETF.RFC.`9309`.File {
    /// Reads a robots.txt file.
    ///
    /// Parsing never fails: every line is tried and the lines that parse are used
    /// (RFC 9309, section 2.3.1.5). The rules are on the byte form of this initializer.
    public init(parsing text: some Swift.StringProtocol, limit: Cardinal = Self.limit) {
        self.init(parsing: Array(text.utf8), limit: limit)
    }

    /// Reads a robots.txt file from its bytes.
    ///
    /// - Only the first `limit` bytes are read, 500 KiB by default (section 2.5). A line that
    ///   the limit cuts is dropped, so a cut path never becomes a shorter, wider rule.
    /// - A leading byte-order mark is skipped. Bytes that are not UTF-8 become U+FFFD.
    /// - CR, LF and CRLF end a line. `#` starts a comment. Keys match in any case, and
    ///   spaces and tabs around keys and values are dropped.
    /// - User-agent lines start a group; a user-agent line after a rule starts the next one.
    ///   A user-agent line with no value is skipped. Rules before the first user-agent line
    ///   are dropped (section 2.2.2). Groups are kept as written, not merged.
    /// - Any other `name: value` line is a ``IETF/RFC/9309/Record`` and does not end a group
    ///   (section 2.2.4). Lines with no `:` or no name are skipped.
    public init(parsing bytes: some Swift.Collection<UInt8>, limit: Cardinal = Self.limit) {
        typealias Text = IETF.RFC.`9309`.Text
        let input = Array(bytes)
        var bytes = Array(input.prefix(limit))
        if bytes.count < input.count {
            let end = bytes.lastIndex { $0 == Text.lineFeed || $0 == Text.carriageReturn }
            bytes.removeSubrange((end.map { bytes.index(after: $0) } ?? bytes.startIndex)...)
        }
        if bytes.starts(with: [0xEF, 0xBB, 0xBF]) {
            bytes.removeFirst(3)
        }

        var groups: [IETF.RFC.`9309`.Group] = []
        var records: [IETF.RFC.`9309`.Record] = []
        var current: IETF.RFC.`9309`.Group? = nil

        for line in Self.lines(bytes) {
            guard let (name, value) = Self.keyValue(line) else { continue }
            do {
                switch Text.Key(name) {
                case .userAgent:
                    guard !value.isEmpty else { continue }
                    let userAgent = try IETF.RFC.`9309`.User.Agent(value)
                    if var group = current, group.rules.isEmpty {
                        group.userAgents.append(userAgent)
                        current = group
                    } else {
                        if let current { groups.append(current) }
                        current = IETF.RFC.`9309`.Group(userAgent: userAgent)
                    }

                case .allow:
                    current?.rules.append(.allow(try IETF.RFC.`9309`.Pattern(value)))

                case .disallow:
                    current?.rules.append(.disallow(try IETF.RFC.`9309`.Pattern(value)))

                case nil:
                    records.append(try IETF.RFC.`9309`.Record(name: name, value: value))
                }
            } catch {
                continue
            }
        }
        if let current { groups.append(current) }
        self.init(groups: groups, records: records)
    }
}

extension IETF.RFC.`9309`.File {
    private static func lines(_ bytes: [UInt8]) -> [ArraySlice<UInt8>] {
        typealias Text = IETF.RFC.`9309`.Text
        var lines: [ArraySlice<UInt8>] = []
        var start = bytes.startIndex
        var index = bytes.startIndex
        while index < bytes.endIndex {
            let byte = bytes[index]
            if byte == Text.lineFeed || byte == Text.carriageReturn {
                lines.append(bytes[start..<index])
                let next = bytes.index(after: index)
                if byte == Text.carriageReturn, next < bytes.endIndex, bytes[next] == Text.lineFeed {
                    index = next
                }
                start = bytes.index(after: index)
            }
            index = bytes.index(after: index)
        }
        if start < bytes.endIndex { lines.append(bytes[start...]) }
        return lines
    }

    /// Splits a line into its key and value, without the comment and the spaces and tabs around them.
    private static func keyValue(_ line: ArraySlice<UInt8>) -> (String, String)? {
        typealias Text = IETF.RFC.`9309`.Text
        let content = line.prefix { $0 != Text.numberSign }
        guard let colon = content.firstIndex(of: Text.colon) else { return nil }
        let name = trimmed(content[..<colon])
        guard !name.isEmpty, !name.contains(where: Text.isWhitespace) else { return nil }
        let value = trimmed(content[content.index(after: colon)...])
        return (String(decoding: name, as: UTF8.self), String(decoding: value, as: UTF8.self))
    }

    private static func trimmed(_ bytes: ArraySlice<UInt8>) -> ArraySlice<UInt8> {
        typealias Text = IETF.RFC.`9309`.Text
        guard let first = bytes.firstIndex(where: { !Text.isWhitespace($0) }),
            let last = bytes.lastIndex(where: { !Text.isWhitespace($0) })
        else { return [] }
        return bytes[first...last]
    }
}
