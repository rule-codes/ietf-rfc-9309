extension IETF.RFC.`9309`.Path {
    @frozen public enum Error: Swift.Error, Sendable, Equatable {
        case relative(String)
        case invalid(String)
    }
}
