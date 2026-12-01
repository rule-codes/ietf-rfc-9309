extension IETF.RFC.`9309`.Path {
    public enum Error: Swift.Error, Sendable, Equatable {
        /// The value does not start with `/`.
        case relative(String)
        /// The value contains a line break or `#`, or starts or ends with a space or tab.
        case invalid(String)
    }
}
