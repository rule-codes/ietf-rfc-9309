extension IETF.RFC.`9309`.Path {
    @frozen public enum Error: Swift.Error, Equatable {
        case relative(String)
        case invalid(String)
    }
}

extension IETF.RFC.`9309`.Path.Error: Swift.Hashable {}
