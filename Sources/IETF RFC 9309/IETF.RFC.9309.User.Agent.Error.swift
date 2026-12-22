extension IETF.RFC.`9309`.User.Agent {
    @frozen public enum Error: Swift.Error, Equatable {
        case invalid(String)
    }
}

extension IETF.RFC.`9309`.User.Agent.Error: Swift.Hashable {}
