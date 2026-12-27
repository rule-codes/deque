#if Stealing
    public import CPU
    public import Synchronization

    extension __QueueDoubleEndedStealing {

        @frozen
        public struct Thief {

            @usableFromInline
            internal let ring: Ring

            @inlinable
            internal init(ring: Ring) {
                self.ring = ring
            }
        }
    }

    extension __QueueDoubleEndedStealing.Thief: Sendable where Element: Sendable {}

    extension __QueueDoubleEndedStealing.Thief {

        @inlinable
        public func steal() -> __QueueDoubleEndedStealing.Steal {
            let t = ring.top.value.load(ordering: .sequentiallyConsistent)
            let b = ring.bottom.value.load(ordering: .sequentiallyConsistent)

            guard b &- t > 0 else { return .empty }

            let element = ring.slots.read(at: t)
            let (won, _) = ring.top.value.compareExchange(
                expected: t,
                desired: t &+ 1,
                successOrdering: .sequentiallyConsistent,
                failureOrdering: .relaxed
            )
            return won ? .stolen(element) : .lost
        }
    }
#endif
