import IETF_RFC_9309
import Testing

enum `IETF.RFC.9309.Matching Tests` {}

extension `IETF.RFC.9309.Matching Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `IETF.RFC.9309.Matching Tests` {
    static let simple = """
        User-Agent: *
        Disallow: *.gif$
        Disallow: /example/
        Allow: /publications/

        User-Agent: foobot
        Disallow:/
        Allow:/example/page.html
        Allow:/example/allowed.gif

        User-Agent: barbot
        User-Agent: bazbot
        Disallow: /example/page.html

        User-Agent: quxbot
        """
}

extension `IETF.RFC.9309.Matching Tests`.Test.Integration {
    @Test
    func `section 5.1: the star group applies to crawlers without a group`() throws {
        let file = Robots.File(parsing: `IETF.RFC.9309.Matching Tests`.simple)
        #expect(!(try Robots.allows(file, "/image.gif", for: "ExampleBot")))
        #expect(!(try Robots.allows(file, "/a/b/image.gif", for: "ExampleBot")))
        #expect(try Robots.allows(file, "/image.gifs", for: "ExampleBot"))
        #expect(!(try Robots.allows(file, "/example/", for: "ExampleBot")))
        #expect(!(try Robots.allows(file, "/example/page.html", for: "ExampleBot")))
        #expect(try Robots.allows(file, "/publications/", for: "ExampleBot"))
        #expect(try Robots.allows(file, "/publications/cover.gif", for: "ExampleBot"))
        #expect(try Robots.allows(file, "/", for: "ExampleBot"))
    }

    @Test
    func `section 5.1: foobot may access only two paths`() throws {
        let file = Robots.File(parsing: `IETF.RFC.9309.Matching Tests`.simple)
        #expect(try Robots.allows(file, "/example/page.html", for: "foobot"))
        #expect(try Robots.allows(file, "/example/allowed.gif", for: "foobot"))
        #expect(!(try Robots.allows(file, "/example/other.html", for: "foobot")))
        #expect(!(try Robots.allows(file, "/", for: "foobot")))
        #expect(!(try Robots.allows(file, "/publications/", for: "foobot")))
    }

    @Test
    func `section 5.1: barbot and bazbot share a group`() throws {
        let file = Robots.File(parsing: `IETF.RFC.9309.Matching Tests`.simple)
        for bot in ["barbot", "bazbot", "BazBot"] {
            #expect(!(try Robots.allows(file, "/example/page.html", for: bot)))
            #expect(try Robots.allows(file, "/example/other.html", for: bot))
            #expect(try Robots.allows(file, "/image.gif", for: bot))
        }
    }

    @Test
    func `section 5.1: quxbot has an empty group and may access everything`() throws {
        let file = Robots.File(parsing: `IETF.RFC.9309.Matching Tests`.simple)
        #expect(file.group(for: try .init("quxbot"))?.rules == [])
        #expect(try Robots.allows(file, "/image.gif", for: "quxbot"))
        #expect(try Robots.allows(file, "/example/", for: "quxbot"))
    }

    @Test
    func `section 5.2: the longest match is used`() throws {
        let file = Robots.File(
            parsing: """
                User-Agent: foobot
                Allow: /example/page/
                Disallow: /example/page/disallowed.gif
                """
        )
        #expect(!(try Robots.allows(file, "/example/page/disallowed.gif", for: "foobot")))
        #expect(try Robots.allows(file, "/example/page/other.gif", for: "foobot"))
        let rule = file.group(for: try .init("foobot"))?.rule(matching: try .init("/example/page/disallowed.gif"))
        #expect(rule == (try Robots.disallow("/example/page/disallowed.gif")))
    }
}

extension `IETF.RFC.9309.Matching Tests`.Test.Unit {
    @Test
    func `section 2.2.1: groups for the same product token are merged`() throws {
        let file = Robots.File(
            parsing:
                "user-agent: ExampleBot\ndisallow: /foo\ndisallow: /bar\n\nuser-agent: ExampleBot\ndisallow: /baz\n"
        )
        let rules = [try Robots.disallow("/foo"), try Robots.disallow("/bar"), try Robots.disallow("/baz")]
        #expect(file.group(for: try .init("examplebot")) == (try Robots.group("examplebot", rules: rules)))
    }

    @Test
    func `section 2.2.1: without a matching group the star group applies`() throws {
        let file = Robots.File(
            parsing: "user-agent: *\ndisallow: /foo\ndisallow: /bar\n\nuser-agent: BazBot\ndisallow: /baz\n"
        )
        let rules = [try Robots.disallow("/foo"), try Robots.disallow("/bar")]
        #expect(file.group(for: try .init("ExampleBot")) == (try Robots.group("*", rules: rules)))
        #expect(try Robots.allows(file, "/baz", for: "ExampleBot"))
        #expect(!(try Robots.allows(file, "/baz", for: "bazbot")))
    }

    @Test
    func `section 2.2.1: with no group for the crawler no rules apply`() throws {
        let file = Robots.File(parsing: "user-agent: BazBot\ndisallow: /\n")
        #expect(file.group(for: try .init("ExampleBot")) == nil)
        #expect(try Robots.allows(file, "/anything", for: "ExampleBot"))
        #expect(try Robots.allows(Robots.File(parsing: ""), "/", for: "ExampleBot"))
    }

    @Test
    func `section 2.2.1: a crawler without a product token gets the star group`() throws {
        let file = Robots.File(parsing: "user-agent: 007\ndisallow: /a\n\nuser-agent: *\ndisallow: /b\n")
        let star = try Robots.group("*", rules: [try Robots.disallow("/b")])
        #expect(file.group(for: try .init("007")) == star)
        #expect(file.group(for: try .init("*")) == star)
    }

    @Test
    func `section 2.2.1: a user-agent value names its leading product token`() throws {
        let file = Robots.File(parsing: "user-agent: ExampleBot/0.1\ndisallow: /\n")
        #expect(!(try Robots.allows(file, "/", for: "examplebot")))
        #expect(try Robots.allows(file, "/", for: "Example"))
    }

    @Test
    func `section 2.2.2: an allow rule wins over an equal disallow rule`() throws {
        let file = Robots.File(parsing: "user-agent: *\ndisallow: /page\nallow: /page\ndisallow: /p*e\nallow: /p*g\n")
        #expect(try Robots.allows(file, "/page", for: "bot"))
        #expect(try Robots.allows(file, "/pag", for: "bot"))
        #expect(!(try Robots.allows(file, "/pxxe", for: "bot")))
    }

    @Test
    func `section 2.2.2: a longer disallow rule wins over a shorter allow rule after it`() throws {
        let file = Robots.File(parsing: "user-agent: *\ndisallow: /page/x\nallow: /page\n")
        #expect(!(try Robots.allows(file, "/page/x", for: "bot")))
        #expect(try Robots.allows(file, "/page/y", for: "bot"))
    }

    @Test
    func `section 2.2.2: the length of a match counts the octets of the rule`() throws {
        let letters = Robots.File(parsing: "user-agent: *\nallow: /aa\ndisallow: /*//\n")
        #expect(!(try Robots.allows(letters, "/aa//", for: "bot")))
        let anchor = Robots.File(parsing: "user-agent: *\ndisallow: /page$\nallow: /page\n")
        #expect(!(try Robots.allows(anchor, "/page", for: "bot")))
        #expect(try Robots.allows(anchor, "/page/", for: "bot"))
    }

    @Test
    func `section 2.2.2: matching is case sensitive and starts at the first octet`() throws {
        let file = Robots.File(parsing: "user-agent: *\ndisallow: /Private\ndisallow: private2\n")
        #expect(!(try Robots.allows(file, "/Private/x", for: "bot")))
        #expect(try Robots.allows(file, "/private/x", for: "bot"))
        #expect(try Robots.allows(file, "/x/Private", for: "bot"))
        #expect(try Robots.allows(file, "/private2", for: "bot"))
    }

    @Test
    func `section 2.2.2: an empty rule and an empty group allow everything`() throws {
        #expect(try Robots.allows(Robots.File(parsing: "user-agent: *\ndisallow:\n"), "/x", for: "bot"))
        #expect(try Robots.allows(Robots.File(parsing: "user-agent: *\n"), "/x", for: "bot"))
    }

    @Test
    func `section 2.2.2: robots.txt is always allowed`() throws {
        let file = Robots.File(parsing: "user-agent: *\ndisallow: /\n")
        #expect(try Robots.allows(file, "/robots.txt", for: "bot"))
        #expect(!(try Robots.allows(file, "/robots.txt.bak", for: "bot")))
    }

    @Test
    func `section 2.2.2, figure 4: percent-encoding is compared as the RFC says`() throws {
        func allows(_ rule: String, _ path: String) throws(Robots.Failure) -> Bool {
            !(try Robots.allows(Robots.File(parsing: "user-agent: *\ndisallow: \(rule)\n"), path, for: "bot"))
        }
        #expect(try allows("/foo/bar?baz=quz", "/foo/bar?baz=quz"))
        #expect(try allows("/foo/bar?baz=https%3A%2F%2Ffoo.bar", "/foo/bar?baz=https%3A%2F%2Ffoo.bar"))
        #expect(try allows("/foo/bar/ツ", "/foo/bar/%E3%83%84"))
        #expect(try allows("/foo/bar/%E3%83%84", "/foo/bar/ツ"))
        #expect(try allows("/foo/bar/%e3%83%84", "/foo/bar/%E3%83%84"))
        #expect(try allows("/foo/bar/%62%61%7A", "/foo/bar/baz"))
        #expect(try allows("/foo/bar/baz", "/foo/bar/%62%61%7A"))
        #expect(!(try allows("/a/b", "/a%2Fb")))
        #expect(try allows("/a b", "/a%20b"))
    }

    @Test
    func `section 2.2.2: different encoded octets do not match`() throws {
        func matches(_ rule: String, _ path: String) throws(Robots.Failure) -> Bool {
            !(try Robots.allows(Robots.File(parsing: "user-agent: *\ndisallow: \(rule)\n"), path, for: "bot"))
        }
        #expect(!(try matches("/%2F", "/%3F")))
        #expect(!(try matches("/%3C", "/%3E")))
        #expect(!(try matches("/%E3", "/%EA")))
    }

    @Test
    func `a percent sign that starts no encoded octet stands for itself`() throws {
        let file = Robots.File(parsing: "user-agent: *\ndisallow: /100%\ndisallow: /%4g\ndisallow: /%zz\n")
        #expect(!(try Robots.allows(file, "/100%25", for: "bot")))
        #expect(!(try Robots.allows(file, "/100%", for: "bot")))
        #expect(!(try Robots.allows(file, "/%254g", for: "bot")))
        #expect(!(try Robots.allows(file, "/%25zz", for: "bot")))
        #expect(try Robots.allows(file, "/zz", for: "bot"))
    }

    @Test
    func `section 2.2.3: a star at the end also matches nothing`() throws {
        let file = Robots.File(parsing: "user-agent: *\ndisallow: /open*\ndisallow: /shut*$\n")
        for path in ["/open", "/open/x", "/shut", "/shut/x"] {
            #expect(!(try Robots.allows(file, path, for: "bot")))
        }
        #expect(try Robots.allows(file, "/ope", for: "bot"))
    }

    @Test
    func `section 2.2.3: star matches any run and dollar ends the match`() throws {
        let file = Robots.File(
            parsing: "user-agent: *\ndisallow: /this/*/exactly\ndisallow: /end$\ndisallow: /*.php$\n"
        )
        #expect(!(try Robots.allows(file, "/this/x/y/exactly", for: "bot")))
        #expect(!(try Robots.allows(file, "/this//exactly/more", for: "bot")))
        #expect(try Robots.allows(file, "/this/exactly", for: "bot"))
        #expect(!(try Robots.allows(file, "/end", for: "bot")))
        #expect(try Robots.allows(file, "/end/", for: "bot"))
        #expect(!(try Robots.allows(file, "/a/b.php", for: "bot")))
        #expect(try Robots.allows(file, "/a/b.php?x=1", for: "bot"))
    }

    @Test
    func `section 2.2.3, figure 6: encoded special characters match them verbatim`() throws {
        let text = "user-agent: *\ndisallow: /path/file-with-a-%2A.html\ndisallow: /path/foo-%24\n"
        let file = Robots.File(parsing: text)
        #expect(!(try Robots.allows(file, "/path/file-with-a-*.html", for: "bot")))
        #expect(try Robots.allows(file, "/path/file-with-a-b.html", for: "bot"))
        #expect(!(try Robots.allows(file, "/path/foo-$", for: "bot")))
        #expect(try Robots.allows(file, "/path/foo-", for: "bot"))
    }
}
