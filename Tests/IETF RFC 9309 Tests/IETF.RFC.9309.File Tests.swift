import IETF_RFC_9309
import Testing

enum `IETF.RFC.9309.File Tests` {}

extension `IETF.RFC.9309.File Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `IETF.RFC.9309.File Tests` {
    static let canonical = """
        User-agent: *
        Disallow: /admin/
        Allow: /admin/public$

        User-agent: ExampleBot
        User-agent: OtherBot
        Disallow:

        Sitemap: https://www.example.com/sitemap.xml

        """
}

extension `IETF.RFC.9309.File Tests`.Test.Unit {
    @Test
    func `a file reads into groups, rules and records`() throws {
        let file = Robots.File(parsing: `IETF.RFC.9309.File Tests`.canonical)
        #expect(
            file.groups == [
                try Robots.group("*", rules: [try Robots.disallow("/admin/"), try Robots.allow("/admin/public$")]),
                try Robots.group("ExampleBot", "OtherBot", rules: [try Robots.disallow("")]),
            ]
        )
        #expect(file.records == [try .sitemap(try .init("https://www.example.com/sitemap.xml"))])
        #expect(file.sitemaps == [try .init("https://www.example.com/sitemap.xml")])
    }

    @Test
    func `a canonical file renders back to the same bytes`() {
        let bytes = Array(`IETF.RFC.9309.File Tests`.canonical.utf8)
        #expect(Robots.File(parsing: bytes).bytes == bytes)
    }

    @Test
    func `a built file writes and reads back to the same file`() throws {
        let file = Robots.File(
            groups: [
                try Robots.group(
                    "*",
                    rules: [try Robots.disallow("/"), try Robots.allow("/pages/"), try Robots.allow("/*.css$")]
                ),
                try Robots.group("foobot", "barbot", rules: [try Robots.disallow("/private/ü%20x")]),
                try Robots.group("quxbot"),
            ],
            records: [try .sitemap(try .init("https://example.com/a.xml")), try Robots.Record(name: "Host", value: "")]
        )
        #expect(Robots.File(parsing: file.bytes) == file)
        #expect(Robots.File(parsing: file.description) == file)
        #expect(
            file.description == """
                User-agent: *
                Disallow: /
                Allow: /pages/
                Allow: /*.css$

                User-agent: foobot
                User-agent: barbot
                Disallow: /private/ü%20x

                User-agent: quxbot

                Sitemap: https://example.com/a.xml
                Host:

                """
        )
    }

    @Test
    func `an empty file writes nothing and reads back empty`() {
        let file = Robots.File()
        #expect(file.bytes.isEmpty)
        #expect(Robots.File(parsing: "") == file)
    }

    @Test
    func `keys match in any case, with comments and whitespace dropped`() throws {
        let file = Robots.File(
            parsing: "# heading\n\tUSER-AGENT : foobot # the bot\r\ndisALLOW:/a#x\rALLOW :  /b  \n"
        )
        let expected = try Robots.group("foobot", rules: [try Robots.disallow("/a"), try Robots.allow("/b")])
        #expect(file.groups == [expected])
    }

    @Test
    func `a group without rules gives its user agents to the next group`() throws {
        let file = Robots.File(
            groups: [
                try Robots.group("a"),
                try Robots.group("b"),
                try Robots.group("c", rules: [try Robots.disallow("/x")]),
                try Robots.group("d"),
            ]
        )
        let merged = try Robots.group("a", "b", "c", rules: [try Robots.disallow("/x")])
        #expect(file.groups == [merged, try Robots.group("d")])
        #expect(Robots.File(parsing: file.bytes) == file)
    }
}

extension `IETF.RFC.9309.File Tests`.Test.`Edge Case` {
    @Test
    func `a record does not end a group`() throws {
        let file = Robots.File(parsing: "User-agent: a\nSitemap: /s.xml\nDisallow: /x\n")
        #expect(file.groups == [try Robots.group("a", rules: [try Robots.disallow("/x")])])
        #expect(file.records == [try Robots.Record(name: "Sitemap", value: "/s.xml")])
    }

    @Test
    func `user-agent lines with blank lines between them share a group`() {
        let file = Robots.File(parsing: "User-agent: a\n\nUser-agent: b\nDisallow: /x\nUser-agent: c\nAllow: /\n")
        #expect(file.groups.map { $0.userAgents.map(\.value) } == [["a", "b"], ["c"]])
    }

    @Test
    func `a line ends at a line feed, a carriage return or both`() throws {
        let expected = Robots.File(
            groups: [try Robots.group("a", rules: [try Robots.disallow("/x"), try Robots.allow("/y")])]
        )
        for end in ["\n", "\r", "\r\n", "\n\r", "\r\r\n"] {
            let lines = ["User-agent: a", "", " \t ", "Disallow: \t/x \t", "Allow: /y"]
            #expect(Robots.File(parsing: lines.joined(separator: end)) == expected)
            #expect(Robots.File(parsing: lines.joined(separator: end) + end) == expected)
        }
    }

    @Test
    func `rules before the first user-agent line are dropped`() throws {
        let file = Robots.File(parsing: "Disallow: /\nUser-agent: a\nAllow: /x\n")
        #expect(file.groups.map(\.rules) == [[try Robots.allow("/x")]])
    }

    @Test
    func `lines that do not parse are skipped`() {
        let file = Robots.File(parsing: "User-agent:\nnonsense\n: value\nbad key: v\nUser-agent: a\nDisallow: /x\n")
        #expect(file.groups.map { $0.userAgents.map(\.value) } == [["a"]])
        #expect(file.records.isEmpty)
    }

    @Test
    func `a byte-order mark is skipped and bad UTF-8 is replaced`() {
        let file = Robots.File(parsing: [0xEF, 0xBB, 0xBF] + Array("User-agent: a\nDisallow: /".utf8) + [0xFF])
        #expect(file.groups.first?.userAgents.map(\.value) == ["a"])
        #expect(file.groups.first?.rules.first?.pattern.value == "/\u{FFFD}")
    }

    @Test
    func `a sitemap record that is not a URI is not in the sitemaps`() {
        let file = Robots.File(parsing: "Sitemap: https://example.com/a.xml\nsitemap: ht tp://bad\nHost: x\n")
        #expect(file.records.count == 3)
        #expect(file.sitemaps.map(\.value) == ["https://example.com/a.xml"])
    }

    @Test
    func `at least 500 kibibytes are read, and a line cut by the limit is dropped`() throws {
        #expect(Robots.File.limit == 512_000)
        let head = "User-agent: *\nDisallow: /a\n"
        let filler = String(repeating: "# filler\n", count: (512_000 - head.utf8.count) / 9)
        let body = head + filler
        let file = Robots.File(parsing: body + "Disallow: /b\n")
        #expect(body.utf8.count <= 512_000)
        #expect(file.groups.first?.rules == [try Robots.disallow("/a")])

        let small = Robots.File(parsing: "User-agent: *\nDisallow: /private\n", limit: 26)
        #expect(small.groups.first?.rules == [])
        let exact = Robots.File(parsing: "User-agent: *\nDisallow: /private", limit: 32)
        #expect(exact.groups.first?.rules == [try Robots.disallow("/private")])
        let larger = Robots.File(parsing: body + "Disallow: /b\n", limit: 1_048_576)
        #expect(larger.groups.first?.rules == [try Robots.disallow("/a"), try Robots.disallow("/b")])
        #expect(Robots.File(parsing: "User-agent: *\n", limit: 0) == Robots.File())
        for end in ["\n", "\r"] {
            let cut = Robots.File(parsing: "User-agent: *\(end)Disallow: /private\(end)", limit: 14)
            #expect(cut == Robots.File(groups: [try Robots.group("*")]))
        }
    }

    @Test
    func `values that cannot be written are refused`() {
        #expect(throws: Robots.Pattern.Error.invalid("/a#b")) { try Robots.Pattern("/a#b") }
        #expect(throws: Robots.Pattern.Error.invalid(" /a")) { try Robots.Pattern(" /a") }
        #expect(throws: Robots.Pattern.Error.invalid("/a\nb")) { try Robots.Pattern("/a\nb") }
        #expect(throws: Robots.Pattern.Error.invalid("/a ")) { try Robots.Pattern("/a ") }
        #expect(throws: Robots.Agent.Error.invalid("")) { try Robots.Agent("") }
        #expect(throws: Robots.Agent.Error.invalid("bot\r")) { try Robots.Agent("bot\r") }
        #expect(throws: Robots.Group.Error.missingUserAgent) { try Robots.Group(userAgents: []) }
        #expect(throws: Robots.Record.Error.invalidName("Disallow")) { try Robots.Record(name: "Disallow", value: "/") }
        #expect(throws: Robots.Record.Error.invalidName("")) { try Robots.Record(name: "", value: "/") }
        #expect(throws: Robots.Record.Error.invalidName("a b")) { try Robots.Record(name: "a b", value: "") }
        #expect(throws: Robots.Record.Error.invalidValue("x # y")) { try Robots.Record(name: "Host", value: "x # y") }
        #expect(throws: Robots.Record.Error.invalidValue("https://example.com/#top")) {
            try Robots.Record.sitemap(try .init("https://example.com/#top"))
        }
    }
}
