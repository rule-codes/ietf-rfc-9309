extension IETF.RFC.`9309`.Pattern {
    @frozen public enum Error: Swift.Error, Equatable {
        case invalid(String)
    }
}

extension IETF.RFC.`9309`.Pattern.Error: Swift.Hashable {}
