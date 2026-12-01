public import IETF_RFC

extension IETF.RFC.`9309`.File {
    /// The group a crawler obeys (RFC 9309, section 2.2.1).
    ///
    /// The crawler and each user-agent line name a product token: `*`, or the leading run of
    /// letters, `_` and `-` in the value, so `ExampleBot/1.0` names `ExampleBot`. The groups
    /// whose user-agent lines name the crawler's token, compared in any case, are merged into
    /// one group in file order. With none, the groups for `*` are merged instead. With neither,
    /// the result is nil and no rules apply.
    public func group(for crawler: IETF.RFC.`9309`.User.Agent) -> IETF.RFC.`9309`.Group? {
        if let token = crawler.productToken, let group = merged(token, as: crawler) { return group }
        return merged("*", as: nil)
    }

    /// True when the crawler may access the path. With no group for the crawler, everything
    /// is allowed.
    public func allows(_ path: IETF.RFC.`9309`.Path, for crawler: IETF.RFC.`9309`.User.Agent) -> Bool {
        group(for: crawler)?.allows(path) ?? true
    }

    /// The matching groups merged into one, named by `userAgent` or else by their own user agents.
    private func merged(_ token: String, as userAgent: IETF.RFC.`9309`.User.Agent?) -> IETF.RFC.`9309`.Group? {
        var result: IETF.RFC.`9309`.Group? = nil
        for group in groups {
            guard let match = group.userAgents.first(where: { $0.productToken == token }) else { continue }
            if result == nil {
                result = IETF.RFC.`9309`.Group(userAgent: userAgent ?? match)
            }
            result?.rules.append(contentsOf: group.rules)
        }
        return result
    }
}
