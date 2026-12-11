extension IETF.RFC.`9309`.User.Agent {
    @frozen public enum Error: Swift.Error, Sendable, Equatable {
        case invalid(String)
    }
}
