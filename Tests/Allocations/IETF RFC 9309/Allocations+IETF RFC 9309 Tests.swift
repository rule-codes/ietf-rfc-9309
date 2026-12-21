#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import IETF_RFC_3986
    import IETF_RFC_9309
    import Testing

    extension Allocations {
        @Test
        func `IETF RFC 9309 values counted by hand`() throws {
            typealias RFC = IETF.RFC.`9309`
            let uri = try IETF.RFC.`3986`.URI("https://example.com/sitemap.xml")
            let pattern = try RFC.Pattern("/private/")
            let path = try RFC.Path("/private/data")
            let agent = try RFC.User.Agent("examplebot")
            let rules = [RFC.Rule.disallow(pattern)]
            let group = RFC.Group(userAgent: agent, rules: rules)
            let record = try RFC.Record(name: "Sitemap", value: "https://example.com/sitemap.xml")
            Self.record("IETF.RFC.`9309`.Path.init(_: IETF.RFC.`3986`.URI)", expected: 1) {
                do throws(RFC.Path.Error) {
                    Benchmark.consume(try RFC.Path(uri))
                } catch {
                    Issue.record(error)
                }
            }
            Self.record("IETF.RFC.`9309`.Record.sitemap(_:)", expected: 1) {
                do throws(RFC.Record.Error) {
                    Benchmark.consume(try RFC.Record.sitemap(uri))
                } catch {
                    Issue.record(error)
                }
            }
            Self.record("IETF.RFC.`9309`.Record.isSitemap", expected: 0) { Benchmark.consume(record.isSitemap) }
            Self.record("IETF.RFC.`9309`.Rule.allow(_:)", expected: 0) { Benchmark.consume(RFC.Rule.allow(pattern)) }
            Self.record("IETF.RFC.`9309`.Rule.disallow(_:)", expected: 0) {
                Benchmark.consume(RFC.Rule.disallow(pattern))
            }
            Self.record("IETF.RFC.`9309`.Rule.init(_:_:)", expected: 0) {
                Benchmark.consume(RFC.Rule(.allowed, pattern))
            }
            Self.record("IETF.RFC.`9309`.Group.init(userAgent:rules:)", expected: 1) {
                Benchmark.consume(RFC.Group(userAgent: agent, rules: rules))
            }
            Self.record("IETF.RFC.`9309`.Group.init(userAgents:rules:)", expected: 1) {
                do throws(RFC.Group.Error) {
                    Benchmark.consume(try RFC.Group(userAgents: [agent], rules: rules))
                } catch {
                    Issue.record(error)
                }
            }
            Self.record("IETF.RFC.`9309`.Group.rule(matching:)", expected: 0) {
                Benchmark.consume(group.rule(matching: path))
            }
            Self.record("IETF.RFC.`9309`.Group.allows(_:)", expected: 0) { Benchmark.consume(group.allows(path)) }
        }

        @Test
        func `IETF RFC 9309 file counted by hand`() throws {
            typealias RFC = IETF.RFC.`9309`
            let text = "User-agent: examplebot\nDisallow: /private/\n"
            let file = RFC.File(parsing: text)
            let path = try RFC.Path("/private/data")
            let agent = try RFC.User.Agent("examplebot")
            Self.record("IETF.RFC.`9309`.File.init(parsing: some Swift.StringProtocol, limit: Cardinal)", expected: 8) {
                Benchmark.consume(RFC.File(parsing: text))
            }
            Self.record("IETF.RFC.`9309`.File.init(parsing: some Swift.Collection<UInt8>, limit: Cardinal)", expected: 8) {
                Benchmark.consume(RFC.File(parsing: Array(text.utf8)))
            }
            Self.record("IETF.RFC.`9309`.File.group(for:)", expected: 1) { Benchmark.consume(file.group(for: agent)) }
            Self.record("IETF.RFC.`9309`.File.allows(_:for:)", expected: 0) {
                Benchmark.consume(file.allows(path, for: agent))
            }
        }
    }
#endif
