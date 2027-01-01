extension SpecTest {
    enum Difference: CaseIterable {
        case partialMark
        case missingColon
        case noName
        case indexPage
        case encoded
        case robotsFile
        case nameForm
    }
}

extension SpecTest.Difference {
    init?(_ item: SpecTest.Case) {
        guard let difference = Self.allCases.first(where: { $0.holds(for: item) }) else { return nil }
        self = difference
    }

    private func holds(for item: SpecTest.Case) -> Bool {
        let isRobotsFile = item.path == "/robots.txt"
        return switch self {
        case .partialMark:
            [[0xEF, 0xBB], [0xEF]].contains { item.robots.starts(with: $0 + "User-Agent".utf8) }

        case .missingColon:
            !item.robots.isEmpty && !item.robots.contains(UInt8(ascii: ":"))

        case .noName:
            item.agent.isEmpty

        case .indexPage:
            item.path.hasSuffix("/") && item.rules.contains("Allow: \(item.path)index.html")

        case .encoded:
            item.path.utf8.contains { $0 >= 0x80 } || (item.rules.contains { $0.contains("%62") } && !item.path.contains("%"))

        case .robotsFile:
            isRobotsFile && !item.isAllowed

        case .nameForm:
            !isRobotsFile && !item.agent.allSatisfy { $0.isASCII && ($0.isLetter || $0 == "_" || $0 == "-") }
        }
    }
}

extension SpecTest.Case {
    fileprivate var rules: [Substring] {
        String(decoding: robots, as: UTF8.self).split(separator: "\n")
    }
}
