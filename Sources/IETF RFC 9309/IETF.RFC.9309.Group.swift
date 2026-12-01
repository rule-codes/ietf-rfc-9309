public import IETF_RFC

extension IETF.RFC.`9309` {
    /// One or more user-agent lines followed by the rules for them (RFC 9309, section 2.2.1).
    public struct Group: Sendable, Hashable {
        /// The user agents of the group, never empty.
        public internal(set) var userAgents: [IETF.RFC.`9309`.User.Agent]
        public internal(set) var rules: [IETF.RFC.`9309`.Rule]

        /// Makes a group for one user agent.
        public init(userAgent: IETF.RFC.`9309`.User.Agent, rules: [IETF.RFC.`9309`.Rule] = []) {
            self.userAgents = [userAgent]
            self.rules = rules
        }

        /// Makes a group for one or more user agents.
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
