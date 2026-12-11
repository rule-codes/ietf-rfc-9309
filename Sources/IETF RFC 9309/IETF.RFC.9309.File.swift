public import IETF_RFC
public import IETF_RFC_3986

extension IETF.RFC.`9309` {
    @frozen public struct File: Sendable, Hashable {
        public let groups: [IETF.RFC.`9309`.Group]
        public let records: [IETF.RFC.`9309`.Record]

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
    public static let limit: Cardinal = 512_000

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
