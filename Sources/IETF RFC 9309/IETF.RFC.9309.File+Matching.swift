public import IETF_RFC

extension IETF.RFC.`9309`.File {
    public func group(for crawler: IETF.RFC.`9309`.User.Agent) -> IETF.RFC.`9309`.Group? {
        let named = contains(named: crawler) ? crawler : nil
        var result: IETF.RFC.`9309`.Group? = nil
        var merged: [IETF.RFC.`9309`.Rule]? = nil
        for group in groups where group.names(named) {
            guard let first = result else {
                let userAgent = named ?? group.userAgents.first { $0.value == "*" }
                result = userAgent.map { IETF.RFC.`9309`.Group(userAgent: $0, rules: group.rules) }
                continue
            }
            if merged == nil {
                var count = 0
                for group in groups where group.names(named) { count &+= group.rules.count }
                var rules: [IETF.RFC.`9309`.Rule] = []
                rules.reserveCapacity(count)
                rules.append(contentsOf: first.rules)
                merged = rules
            }
            merged?.append(contentsOf: group.rules)
        }
        if let merged { result?.rules = merged }
        return result
    }

    public func allows(_ path: IETF.RFC.`9309`.Path, for crawler: IETF.RFC.`9309`.User.Agent) -> Bool {
        if path.value == "/robots.txt" { return true }
        let named = contains(named: crawler) ? crawler : nil
        var best: (rule: IETF.RFC.`9309`.Rule, specificity: Int)? = nil
        for group in groups where group.names(named) {
            group.select(matching: path, into: &best)
        }
        return best?.rule.kind != .forbidden
    }

    private func contains(named crawler: IETF.RFC.`9309`.User.Agent) -> Bool {
        groups.contains { $0.names(crawler) }
    }
}

extension IETF.RFC.`9309`.Group {
    fileprivate func names(_ crawler: IETF.RFC.`9309`.User.Agent?) -> Bool {
        guard let crawler else { return userAgents.contains { $0.value == "*" } }
        return userAgents.contains { $0.hasSameProductToken(as: crawler) }
    }
}
