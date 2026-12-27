#if Stealing
    public import CPU
    public import Index
    public import Synchronization

    @_documentation(visibility: public)
    @frozen
    public struct __QueueDoubleEndedStealing<Element: BitwiseCopyable>: ~Copyable {

        @usableFromInline
        internal let ring: Ring

        @inlinable
        public init(capacity: Index<Element>.Count) {
            self.ring = Ring(capacity: capacity)
        }
    }

    @available(*, unavailable, message: "The owner's handle stays on the thread that owns the deque.")
    extension __QueueDoubleEndedStealing: Sendable {}

    extension __QueueDoubleEndedStealing {

        @inlinable
        public var thief: Thief { Thief(ring: ring) }

        @inlinable
        public var capacity: Index<Element>.Count {
            ring.capacity
        }

        @inlinable
        public var count: Index<Element>.Count {
            let b = ring.bottom.value.load(ordering: .relaxed)
            let t = ring.top.value.load(ordering: .relaxed)
            return .init(UInt(bitPattern: Swift.max(0, b &- t)))
        }

        @inlinable
        public var isEmpty: Bool {
            ring.bottom.value.load(ordering: .relaxed) &- ring.top.value.load(ordering: .relaxed) <= 0
        }

        @inlinable
        public func push(_ element: Element) -> Element? {
            let b = ring.bottom.value.load(ordering: .relaxed)
            let t = ring.top.value.load(ordering: .acquiring)
            guard b &- t < Int(bitPattern: ring.capacity) else { return element }

            ring.slots.write(element, at: b)
            ring.bottom.value.store(b &+ 1, ordering: .releasing)
            return nil
        }

        @inlinable
        public func take() -> Element? {
            let oldB = ring.bottom.value.load(ordering: .relaxed)
            let b = oldB &- 1
            ring.bottom.value.store(b, ordering: .sequentiallyConsistent)
            let t = ring.top.value.load(ordering: .sequentiallyConsistent)

            let left = b &- t
            if left < 0 {
                ring.bottom.value.store(oldB, ordering: .relaxed)
                return nil
            }

            let element = ring.slots.read(at: b)
            if left > 0 { return element }

            let (won, _) = ring.top.value.compareExchange(
                expected: t,
                desired: t &+ 1,
                successOrdering: .sequentiallyConsistent,
                failureOrdering: .relaxed
            )
            ring.bottom.value.store(oldB, ordering: .relaxed)
            return won ? element : nil
        }
    }
#endif
