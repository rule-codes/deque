#if Stealing
    public import CPU
    public import Index
    public import Synchronization

    @_documentation(visibility: public)
    @safe
    @frozen
    public struct __QueueDoubleEndedStealing<Element: BitwiseCopyable>: ~Copyable {

        @usableFromInline
        internal let ring: Ring

        @inlinable
        public init(capacity: Index<Element>.Count) {
            self.ring = Ring(capacity: Int(bitPattern: capacity))
        }
    }

    @available(*, unavailable, message: "The owner's handle stays on the thread that owns the deque.")
    extension __QueueDoubleEndedStealing: Sendable {}

    extension __QueueDoubleEndedStealing {

        @inlinable
        public var thief: Thief { Thief(ring: ring) }

        @inlinable
        public var capacity: Index<Element>.Count {
            Self.count(ring.mask + 1)
        }

        @inlinable
        public var count: Index<Element>.Count {
            let b = ring.bottom.value.load(ordering: .relaxed)
            let t = ring.top.value.load(ordering: .relaxed)
            return Self.count(Swift.max(0, b - t))
        }

        @inlinable
        internal static func count(_ value: Int) -> Index<Element>.Count {
            do {
                return try .init(value)
            } catch {
                preconditionFailure("A count of the ring is non-negative by construction")
            }
        }

        @inlinable
        public var isEmpty: Bool {
            ring.bottom.value.load(ordering: .relaxed) <= ring.top.value.load(ordering: .relaxed)
        }

        @inlinable
        public func push(_ element: Element) -> Element? {
            let b = ring.bottom.value.load(ordering: .relaxed)
            let t = ring.top.value.load(ordering: .acquiring)
            if b - t > ring.mask { return element }

            // SAFETY: `b & mask` is below the capacity, and only the owner writes the slot at the bottom.
            unsafe ring.elements.advanced(by: b & ring.mask).pointee = element
            ring.bottom.value.store(b + 1, ordering: .releasing)
            return nil
        }

        @inlinable
        public func take() -> Element? {
            let oldB = ring.bottom.value.load(ordering: .relaxed)
            let b = oldB - 1
            ring.bottom.value.store(b, ordering: .sequentiallyConsistent)
            let t = ring.top.value.load(ordering: .sequentiallyConsistent)

            if t > b {
                ring.bottom.value.store(oldB, ordering: .relaxed)
                return nil
            }

            // SAFETY: `b & mask` is below the capacity; the owner's earlier push published the slot.
            let element = unsafe ring.elements.advanced(by: b & ring.mask).pointee
            if t < b { return element }

            let (won, _) = ring.top.value.compareExchange(
                expected: t,
                desired: t + 1,
                successOrdering: .sequentiallyConsistent,
                failureOrdering: .relaxed
            )
            ring.bottom.value.store(oldB, ordering: .relaxed)
            return won ? element : nil
        }
    }
#endif
