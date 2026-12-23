#if Stealing
    extension __QueueDoubleEndedStealing {

        @frozen
        public enum Steal {
            case stolen(Element)
            case empty
            case lost
        }
    }

    extension __QueueDoubleEndedStealing.Steal: Sendable where Element: Sendable {}

    extension __QueueDoubleEndedStealing.Steal: Equatable where Element: Equatable {}

    extension __QueueDoubleEndedStealing.Steal: Hashable where Element: Hashable {}
#endif
