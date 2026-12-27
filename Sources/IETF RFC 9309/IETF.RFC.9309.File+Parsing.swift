public import Cardinal
public import IETF_RFC

extension IETF.RFC.`9309`.File {
    public init(parsing text: some Swift.StringProtocol, limit: Cardinal = Self.limit) {
        self.init(parsing: Array(text.utf8), limit: limit)
    }

    public init(parsing bytes: some Swift.Collection<UInt8>, limit: Cardinal = Self.limit) {
        let input = Array(bytes)
        var bytes = input.prefix(limit)
        if bytes.count < input.count {
            while let last = bytes.last, !IETF.RFC.`9309`.Text.isLineEnd(last) { bytes = bytes.dropLast() }
        }
        if bytes.starts(with: [0xEF, 0xBB, 0xBF]) {
            bytes = bytes.dropFirst(3)
        }

        var groups: [IETF.RFC.`9309`.Group] = []
        var records: [IETF.RFC.`9309`.Record] = []
        var current: IETF.RFC.`9309`.Group? = nil

        while !bytes.isEmpty {
            let line = bytes.prefix { !IETF.RFC.`9309`.Text.isLineEnd($0) }
            bytes = bytes.dropFirst(line.count).dropFirst()
            guard let (name, value) = IETF.RFC.`9309`.Text.keyValue(line) else { continue }
            do {
                switch IETF.RFC.`9309`.Text.Key(name) {
                case .userAgent:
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
    fileprivate static func keyValue(_ line: ArraySlice<UInt8>) -> (String, String)? {
        let content = line.prefix { $0 != numberSign }
        guard let separator = content.firstIndex(of: colon) else { return nil }
        let name = trimmed(content[..<separator])
        guard !name.isEmpty, !name.contains(where: isWhitespace) else { return nil }
        let value = trimmed(content[content.index(after: separator)...])
        return (String(decoding: name, as: UTF8.self), String(decoding: value, as: UTF8.self))
    }

    fileprivate static func trimmed(_ bytes: ArraySlice<UInt8>) -> ArraySlice<UInt8> {
        var result = bytes.drop(while: isWhitespace)
        while let last = result.last, isWhitespace(last) { result = result.dropLast() }
        return result
    }
}
