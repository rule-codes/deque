#if Stealing
    public import CPU
    public import Synchronization

    extension __QueueDoubleEndedStealing {

        @safe
        @usableFromInline
        internal final class Ring {

            @usableFromInline
            internal let elements: UnsafeMutablePointer<Element>

            @usableFromInline
            internal let mask: Int

            @usableFromInline
            internal let top: CPU.Cache.Padded<Atomic<Int>>

            @usableFromInline
            internal let bottom: CPU.Cache.Padded<Atomic<Int>>

            @inlinable
            internal init(capacity: Int) {
                precondition(
                    capacity > 0 && (capacity & (capacity - 1)) == 0,
                    "capacity must be a power of two"
                )
                self.mask = capacity - 1
                unsafe self.elements = UnsafeMutablePointer<Element>.allocate(capacity: capacity)
                self.top = CPU.Cache.Padded(Atomic<Int>(0))
                self.bottom = CPU.Cache.Padded(Atomic<Int>(0))
            }

            @inlinable
            deinit {
                unsafe elements.deallocate()
            }
        }
    }

    // swift-linter:disable:next unchecked sendable without reason
    // REASON: the owner and its thieves share the ring by design; the atomic top and bottom order every hand-off
    // of a slot (Chase and Lev), the elements are BitwiseCopyable, and the pointer and mask do not change after init.
    extension __QueueDoubleEndedStealing.Ring: @unchecked Sendable where Element: Sendable {}
#endif
