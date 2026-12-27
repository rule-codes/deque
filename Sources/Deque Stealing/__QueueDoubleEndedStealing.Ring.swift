#if Stealing
    public import CPU
    public import Index
    public import Synchronization

    extension __QueueDoubleEndedStealing {

        @usableFromInline
        internal final class Ring {

            @usableFromInline
            internal let slots: Slots

            @usableFromInline
            internal let capacity: Index<Element>.Count

            @usableFromInline
            internal let top: CPU.Cache.Padded<Atomic<Int>>

            @usableFromInline
            internal let bottom: CPU.Cache.Padded<Atomic<Int>>

            @inlinable
            internal init(capacity: Index<Element>.Count) {
                self.slots = Slots(capacity: capacity)
                self.capacity = capacity
                self.top = CPU.Cache.Padded(Atomic<Int>(0))
                self.bottom = CPU.Cache.Padded(Atomic<Int>(0))
            }
        }
    }

    extension __QueueDoubleEndedStealing.Ring: Sendable where Element: Sendable {}
#endif
