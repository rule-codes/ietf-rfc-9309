public import IETF_RFC

extension IETF.RFC.`9309`.File {
    /// The file as UTF-8 bytes, ready to serve as `text/plain` at `/robots.txt`.
    ///
    /// Each group is written as its `User-agent` lines and then its rules, groups apart by a
    /// blank line. The other records follow after a blank line. Lines end with LF.
    public var bytes: [UInt8] {
        Array(text.utf8)
    }

    private var text: String {
        var blocks: [String] = []
        for group in groups {
            var block = ""
            for userAgent in group.userAgents.map(\.value) {
                block += "User-agent: \(userAgent)\n"
            }
            for rule in group.rules {
                let key = rule.kind == .allow ? "Allow" : "Disallow"
                let path = rule.pattern.value
                block += path.isEmpty ? "\(key):\n" : "\(key): \(path)\n"
            }
            blocks.append(block)
        }
        if !records.isEmpty {
            var block = ""
            for record in records {
                block += record.value.isEmpty ? "\(record.name):\n" : "\(record.name): \(record.value)\n"
            }
            blocks.append(block)
        }
        return blocks.joined(separator: "\n")
    }
}

extension IETF.RFC.`9309`.File: CustomStringConvertible {
    public var description: String { text }
}
