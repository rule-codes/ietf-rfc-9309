extension IETF.RFC.`9309`.Record {
    @frozen public enum Error: Swift.Error, Sendable, Equatable {
        case invalidName(String)
        case invalidValue(String)
    }
}
