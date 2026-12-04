extension __QueueDoubleEnded where S: ~Copyable {

    /// Whether removing every element keeps the deque's capacity or releases it.
    public enum Retention: Sendable, Hashable {
        case kept
        case released
    }
}
