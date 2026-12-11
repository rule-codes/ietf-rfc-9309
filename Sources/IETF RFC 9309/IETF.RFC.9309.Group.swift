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
