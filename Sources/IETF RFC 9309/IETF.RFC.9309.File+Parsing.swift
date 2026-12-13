public import Cardinal
public import IETF_RFC

extension IETF.RFC.`9309`.File {
    public init(parsing text: some Swift.StringProtocol, limit: Cardinal = Self.limit) {
        self.init(parsing: Array(text.utf8), limit: limit)
    }

    public init(parsing bytes: some Swift.Collection<UInt8>, limit: Cardinal = Self.limit) {
        let input = Array(bytes)
        var bytes = Array(input.prefix(limit))
        if bytes.count < input.count {
            let end = bytes.lastIndex {
                $0 == IETF.RFC.`9309`.Text.lineFeed || $0 == IETF.RFC.`9309`.Text.carriageReturn
            }
            bytes.removeSubrange((end.map { bytes.index(after: $0) } ?? bytes.startIndex)...)
        }
        if bytes.starts(with: [0xEF, 0xBB, 0xBF]) {
            bytes.removeFirst(3)
        }

        var groups: [IETF.RFC.`9309`.Group] = []
        var records: [IETF.RFC.`9309`.Record] = []
        var current: IETF.RFC.`9309`.Group? = nil

        for line in IETF.RFC.`9309`.Text.lines(bytes) {
            guard let (name, value) = IETF.RFC.`9309`.Text.keyValue(line) else { continue }
            do {
                switch IETF.RFC.`9309`.Text.Key(name) {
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

                case .allowed:
                    current?.rules.append(.allow(try IETF.RFC.`9309`.Pattern(value)))

                case .forbidden:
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

extension IETF.RFC.`9309`.Text {
    fileprivate static func lines(_ bytes: [UInt8]) -> [ArraySlice<UInt8>] {
        var lines: [ArraySlice<UInt8>] = []
        var start = bytes.startIndex
        var index = bytes.startIndex
        while index < bytes.endIndex {
            let byte = bytes[index]
            if byte == lineFeed || byte == carriageReturn {
                lines.append(bytes[start..<index])
                let next = bytes.index(after: index)
                if byte == carriageReturn, next < bytes.endIndex, bytes[next] == lineFeed {
                    index = next
                }
                start = bytes.index(after: index)
            }
            index = bytes.index(after: index)
        }
        if start < bytes.endIndex { lines.append(bytes[start...]) }
        return lines
    }

    fileprivate static func keyValue(_ line: ArraySlice<UInt8>) -> (String, String)? {
        let content = line.prefix { $0 != numberSign }
        guard let separator = content.firstIndex(of: colon) else { return nil }
        let name = trimmed(content[..<separator])
        guard !name.isEmpty, !name.contains(where: isWhitespace) else { return nil }
        let value = trimmed(content[content.index(after: separator)...])
        return (String(decoding: name, as: UTF8.self), String(decoding: value, as: UTF8.self))
    }

    fileprivate static func trimmed(_ bytes: ArraySlice<UInt8>) -> ArraySlice<UInt8> {
        guard let first = bytes.firstIndex(where: { !isWhitespace($0) }),
            let last = bytes.lastIndex(where: { !isWhitespace($0) })
        else { return [] }
        return bytes[first...last]
    }
}
