extension IETF.RFC.`9309` {
    struct Matcher {
        let source: String.UTF8View
        let anchored: Bool

        init(_ pattern: IETF.RFC.`9309`.Pattern) {
            self.source = pattern.value.utf8
            self.anchored = source.last == IETF.RFC.`9309`.Matcher.dollar
        }
    }
}

extension IETF.RFC.`9309`.Matcher {
    static let wildcard: UInt8 = 0x2A
    static let dollar: UInt8 = 0x24
    static let percent: UInt8 = 0x25

    var specificity: Int {
        var cursor = Cursor(source, pattern: true)
        var count = anchored ? 1 : 0
        while cursor.next() != nil { count += 1 }
        return count
    }

    func matches(_ path: IETF.RFC.`9309`.Path) -> Bool {
        matches(Cursor(path.value.utf8, pattern: false))
    }

    private func matches(_ path: Cursor) -> Bool {
        guard !source.isEmpty else { return false }
        var p = Cursor(source, pattern: true)
        var s = path
        var star: Cursor? = nil
        var mark = s
        while true {
            var next = s
            guard let byte = next.next() else { break }
            var after = p
            let expected = after.next()
            if expected == nil, !anchored { return true }
            if expected == Self.wildcard {
                p = after
                star = after
                mark = s
            } else if expected == byte {
                p = after
                s = next
            } else if let star {
                p = star
                _ = mark.next()
                s = mark
            } else {
                return false
            }
        }
        while true {
            var after = p
            guard after.next() == Self.wildcard else { break }
            p = after
        }
        return p.next() == nil
    }
}
