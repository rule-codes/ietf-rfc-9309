public import IETF_RFC

extension IETF.RFC.`9309`.Group {
    /// The rule that decides the path: the matching rule with the most octets, an `allow`
    /// rule over an equally long `disallow` rule (RFC 9309, section 2.2.2). Nil when no rule
    /// matches. Matching starts at the first octet of the path and is case sensitive.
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
                    specificity == current.specificity && rule.kind == .allow && current.rule.kind == .disallow
                guard longer || allowOnTie else { continue }
            }
            best = (rule, specificity)
        }
        return best?.rule
    }

    /// True unless the rule that decides the path is a `disallow` rule. `/robots.txt` is
    /// always allowed.
    public func allows(_ path: IETF.RFC.`9309`.Path) -> Bool {
        if path.value == "/robots.txt" { return true }
        return rule(matching: path)?.kind != .disallow
    }
}
