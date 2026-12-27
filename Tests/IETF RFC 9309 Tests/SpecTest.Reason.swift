extension SpecTest {
    enum Reason: String, CaseIterable {
        case partialMark = "A byte order mark cut short is not one, so the first line is not a user-agent line of the grammar of RFC 9309 section 2.2 and its group does not start."
        case missingColon = "Google reads a line without a colon; the grammar of RFC 9309 section 2.2 asks for one."
        case noName = "An empty string is no product token, and the package refuses it as a crawler name."
        case indexPage = "Google reads a pattern that ends in index.html as also allowing its folder; RFC 9309 has no such rule."
        case encoded = "RFC 9309 section 2.2.2 percent-encodes both sides before comparing and gives %62%61%7A as matching baz; the test expects the caller to have encoded the URL."
        case robotsFile = "RFC 9309 section 2.2.2 says that /robots.txt is implicitly allowed."
        case nameForm = "The crawler name holds a digit or a space, which RFC 9309 section 2.2.1 does not allow in a product token; the package compares the token both names begin with."
    }
}
