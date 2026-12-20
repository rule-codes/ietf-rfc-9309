public import IETF_RFC

extension IETF.RFC.`9309` {
    @frozen public struct Group: Sendable, Hashable {
        public internal(set) var userAgents: [IETF.RFC.`9309`.User.Agent]
        public internal(set) var rules: [IETF.RFC.`9309`.Rule]

        public init(userAgent: IETF.RFC.`9309`.User.Agent, rules: [IETF.RFC.`9309`.Rule] = []) {
            self.userAgents = [userAgent]
            self.rules = rules
        }

        public init(
            userAgents: [IETF.RFC.`9309`.User.Agent],
            rules: [IETF.RFC.`9309`.Rule] = []
        ) throws(Error) {
            guard !userAgents.isEmpty else { throw .missingUserAgent }
            self.userAgents = userAgents
            self.rules = rules
        }
    }
}

extension IETF.RFC.`9309`.Group {
    public func rule(matching path: IETF.RFC.`9309`.Path) -> IETF.RFC.`9309`.Rule? {
        var best: (rule: IETF.RFC.`9309`.Rule, specificity: Int)? = nil
        select(matching: path, into: &best)
        return best?.rule
    }

    public func allows(_ path: IETF.RFC.`9309`.Path) -> Bool {
        if path.value == "/robots.txt" { return true }
        return rule(matching: path)?.kind != .forbidden
    }

    func select(
        matching path: IETF.RFC.`9309`.Path,
        into best: inout (rule: IETF.RFC.`9309`.Rule, specificity: Int)?
    ) {
        for rule in rules {
            let matcher = IETF.RFC.`9309`.Matcher(rule.pattern)
            guard matcher.matches(path) else { continue }
            let specificity = matcher.specificity
            if let current = best {
                let longer = specificity > current.specificity
                let allowOnTie =
                    specificity == current.specificity && rule.kind == .allowed && current.rule.kind == .forbidden
                guard longer || allowOnTie else { continue }
            }
            best = (rule, specificity)
        }
    }
}
