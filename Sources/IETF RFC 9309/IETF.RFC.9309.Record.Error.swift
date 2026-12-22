extension IETF.RFC.`9309`.Record {
    @frozen public enum Error: Swift.Error, Equatable {
        case invalidName(String)
        case invalidValue(String)
    }
}

extension IETF.RFC.`9309`.Record.Error: Swift.Hashable {}
