extension IETF.RFC.`9309`.User.Agent {
    public enum Error: Swift.Error, Sendable, Equatable {
        /// The value is empty, contains a line break or `#`, or starts or ends with a space or tab.
        case invalid(String)
    }
}
