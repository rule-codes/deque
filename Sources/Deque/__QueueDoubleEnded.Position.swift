extension __QueueDoubleEnded where S: ~Copyable {

    /// An end of the deque.
    public enum Position: Sendable, Equatable {
        case front
        case back
    }
}
