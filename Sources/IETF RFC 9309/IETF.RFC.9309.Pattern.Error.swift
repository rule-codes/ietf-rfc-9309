extension IETF.RFC.`9309`.Pattern {
    public enum Error: Swift.Error, Sendable, Equatable {
        /// The value contains a line break or `#`, or starts or ends with a space or tab.
        case invalid(String)
    }
}
