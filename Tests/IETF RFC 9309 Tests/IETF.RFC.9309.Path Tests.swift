import IETF_RFC_9309
import Testing

enum `IETF.RFC.9309.Path Tests` {}

extension `IETF.RFC.9309.Path Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `IETF.RFC.9309.Path Tests`.Test.Unit {
    @Test
    func `a path starts with a slash and keeps its query`() throws {
        #expect(try Robots.Path("/a/b?c=d").value == "/a/b?c=d")
        #expect(try Robots.Path("/").value == "/")
    }

    @Test
    func `a URI gives its path and query, without its fragment`() throws {
        #expect(try Robots.Path(try IETF.RFC.`3986`.URI("https://example.com/a/b?c=d#e")).value == "/a/b?c=d")
        #expect(try Robots.Path(try IETF.RFC.`3986`.URI("https://example.com")).value == "/")
        #expect(try Robots.Path(try IETF.RFC.`3986`.URI("https://example.com?q=1")).value == "/?q=1")
    }
}

extension `IETF.RFC.9309.Path Tests`.Test.`Edge Case` {
    @Test
    func `a path that cannot be matched is refused`() {
        #expect(throws: Robots.Path.Error.relative("a/b")) { try Robots.Path("a/b") }
        #expect(throws: Robots.Path.Error.relative("")) { try Robots.Path("") }
        #expect(throws: Robots.Path.Error.invalid("/a#b")) { try Robots.Path("/a#b") }
        #expect(throws: Robots.Path.Error.invalid("/a\n")) { try Robots.Path("/a\n") }
        #expect(throws: Robots.Path.Error.relative("a@example.com")) {
            try Robots.Path(try IETF.RFC.`3986`.URI("mailto:a@example.com"))
        }
    }
}
