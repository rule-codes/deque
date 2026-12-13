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

            if t >= b { return .empty }

            // SAFETY: `t & mask` is below the capacity; the compare-exchange on top decides whether the element
            // read is this thief's. A slot the owner writes again meanwhile makes the compare-exchange fail.
            let element = unsafe ring.elements.advanced(by: t & ring.mask).pointee
            let (won, _) = ring.top.value.compareExchange(
                expected: t,
                desired: t + 1,
                successOrdering: .sequentiallyConsistent,
                failureOrdering: .relaxed
            )
            return won ? .stolen(element) : .lost
        }
    }
#endif
