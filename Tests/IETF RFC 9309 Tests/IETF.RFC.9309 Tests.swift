import IETF_RFC_9309
import Testing

@Suite
struct `IETF.RFC.9309 Tests` {
    @Test
    func `a file is built, written, read and matched`() throws {
        let robots = IETF.RFC.`9309`.File(
            groups: [
                IETF.RFC.`9309`.Group(
                    userAgent: try .init("*"),
                    rules: [.disallow(try .init("/admin/")), .allow(try .init("/admin/public$"))]
                )
            ],
            records: [try .sitemap(try .init("https://www.example.com/sitemap.xml"))]
        )
        #expect(
            robots.bytes
                == Array(
                    "User-agent: *\nDisallow: /admin/\nAllow: /admin/public$\n\nSitemap: https://www.example.com/sitemap.xml\n"
                        .utf8
                )
        )

        let read = IETF.RFC.`9309`.File(parsing: robots.bytes)
        #expect(read == robots)
        #expect(!read.allows(try .init("/admin/settings"), for: try .init("ExampleBot")))
        #expect(read.allows(try .init("/admin/public"), for: try .init("ExampleBot")))
        #expect(read.sitemaps == [try .init("https://www.example.com/sitemap.xml")])
    }

    @Test
    func `a group forbids what its rules forbid, but never robots.txt`() throws {
        let group = IETF.RFC.`9309`.Group(userAgent: try .init("*"), rules: [.disallow(try .init("/"))])
        #expect(!group.allows(try .init("/page")))
        #expect(group.allows(try .init("/robots.txt")))
        #expect(IETF.RFC.`9309`.Group(userAgent: try .init("*")).allows(try .init("/page")))
    }
}

enum Robots {
    typealias File = IETF.RFC.`9309`.File
    typealias Group = IETF.RFC.`9309`.Group
    typealias Rule = IETF.RFC.`9309`.Rule
    typealias Record = IETF.RFC.`9309`.Record
    typealias Pattern = IETF.RFC.`9309`.Pattern
    typealias Path = IETF.RFC.`9309`.Path
    typealias Agent = IETF.RFC.`9309`.User.Agent

    enum Failure: Swift.Error {
        case pattern(Pattern.Error)
        case agent(Agent.Error)
        case group(Group.Error)
        case path(Path.Error)
    }

    static func allow(_ pattern: String) throws(Pattern.Error) -> Rule {
        .allow(try Pattern(pattern))
    }

    static func disallow(_ pattern: String) throws(Pattern.Error) -> Rule {
        .disallow(try Pattern(pattern))
    }

    static func group(_ agents: String..., rules: [Rule] = []) throws(Failure) -> Group {
        var values: [Agent] = []
        for agent in agents {
            do throws(Agent.Error) {
                values.append(try Agent(agent))
            } catch {
                throw .agent(error)
            }
        }
        do throws(Group.Error) {
            return try Group(userAgents: values, rules: rules)
        } catch {
            throw .group(error)
        }
    }

    static func allows(_ file: File, _ path: String, for crawler: String) throws(Failure) -> Bool {
        let target: Path
        let agent: Agent
        do throws(Path.Error) {
            target = try Path(path)
        } catch {
            throw .path(error)
        }
        do throws(Agent.Error) {
            agent = try Agent(crawler)
        } catch {
            throw .agent(error)
        }
        return file.allows(target, for: agent)
    }
}
