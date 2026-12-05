public import IETF_RFC
public import IETF_RFC_3986

extension IETF.RFC.`9309` {
    /// A robots.txt file: its groups, in order, and its other records, in order.
    public struct File: Sendable, Hashable {
        public let groups: [IETF.RFC.`9309`.Group]
        public let records: [IETF.RFC.`9309`.Record]

        /// Makes a file. A group without rules that is not the last group gives its user agents
        /// to the next group, as reading the written file would (RFC 9309, section 2.2): only the
        /// last group can have no rules.
        public init(
            groups: [IETF.RFC.`9309`.Group] = [],
            records: [IETF.RFC.`9309`.Record] = []
        ) {
            var result: [IETF.RFC.`9309`.Group] = []
            var carried: [IETF.RFC.`9309`.User.Agent] = []
            for (index, group) in groups.enumerated() {
                var group = group
                group.userAgents.insert(contentsOf: carried, at: 0)
                carried = []
                if group.rules.isEmpty, index != groups.indices.last {
                    carried = group.userAgents
                } else {
                    result.append(group)
                }
            }
            self.groups = result
            self.records = records
        }
    }
}

extension IETF.RFC.`9309`.File {
    /// The smallest parse limit RFC 9309 allows, in bytes: 500 kibibytes (section 2.5).
    public static let limit: Cardinal = 512_000

    /// The `Sitemap` records whose values are URIs.
    public var sitemaps: [IETF.RFC.`3986`.URI] {
        var uris: [IETF.RFC.`3986`.URI] = []
        for record in records where record.isSitemap {
            do throws(IETF.RFC.`3986`.Error) {
                uris.append(try IETF.RFC.`3986`.URI(record.value))
            } catch {
                continue
            }
        }
        return uris
    }
}
