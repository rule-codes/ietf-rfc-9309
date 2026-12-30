public import IETF_RFC

extension IETF.RFC.`9309`.File {
    public var bytes: [UInt8] {
        Array(text.utf8)
    }

    private var text: String {
        var blocks: [String] = []
        for group in groups {
            var block = ""
            for userAgent in group.userAgents.map({ $0.value }) {
                block += "User-agent: \(userAgent)\n"
            }
            for rule in group.rules {
                let key = rule.kind == .allowed ? "Allow" : "Disallow"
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
