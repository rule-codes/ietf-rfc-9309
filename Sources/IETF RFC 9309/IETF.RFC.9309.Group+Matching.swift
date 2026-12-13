public import IETF_RFC

extension IETF.RFC.`9309`.Group {
    public func rule(matching path: IETF.RFC.`9309`.Path) -> IETF.RFC.`9309`.Rule? {
        let target = IETF.RFC.`9309`.Matcher.normalized(path)
        var best: (rule: IETF.RFC.`9309`.Rule, specificity: Int)? = nil
        for rule in rules {
            let matcher = IETF.RFC.`9309`.Matcher(rule.pattern)
            guard matcher.matches(target) else { continue }
            let specificity = matcher.specificity
            if let current = best {
                let longer = specificity > current.specificity
                let allowOnTie =
                    specificity == current.specificity && rule.kind == .allowed && current.rule.kind == .forbidden
                guard longer || allowOnTie else { continue }
            }
            best = (rule, specificity)
        }
        return best?.rule
    }

    public func allows(_ path: IETF.RFC.`9309`.Path) -> Bool {
        if path.value == "/robots.txt" { return true }
        return rule(matching: path)?.kind != .forbidden
    }
}
