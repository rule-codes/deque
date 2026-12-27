#if Stealing
    public import Index
    public import Memory
    public import Storage
    public import Synchronization

    extension __QueueDoubleEndedStealing {

        @usableFromInline
        internal struct Slots: ~Copyable {

            @usableFromInline
            internal let words: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Atomic<UInt64>>

            @usableFromInline
            internal let mask: Int

            @inlinable
            internal init(capacity: Index<Element>.Count) {
                let slots = Self.count(for: UInt(bitPattern: Int(bitPattern: capacity)))
                let (total, isOver) = slots.multipliedReportingOverflow(by: UInt(bitPattern: Self.width &* 8))
                self.words = Self.zeros(bytes: isOver ? .max : total)
                self.mask = Int(bitPattern: slots &- 1)
            }
        }
    }

    extension __QueueDoubleEndedStealing.Slots: Sendable where Element: Sendable {}

    extension __QueueDoubleEndedStealing.Slots {

        @inlinable
        internal static var width: Int {
            (MemoryLayout<Element>.stride &+ 7) / 8
        }

        @inlinable
        internal static func count(for capacity: UInt) -> UInt {
            let bits = UInt.bitWidth &- (Swift.max(capacity, 1) &- 1).leadingZeroBitCount
            return Swift.max(capacity, 1 << bits)
        }

        @inlinable
        internal static func zeros(
            bytes: UInt
        ) -> Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Atomic<UInt64>> {
            let heap = Memory.Heap(byteCount: .init(bytes), alignment: Memory.Alignment(of: Atomic<UInt64>.self))
            var words = Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Atomic<UInt64>>(allocation: .init(heap))
            var filled: Index<Atomic<UInt64>>.Count = .zero
            // SAFETY: the words are fresh memory, so none is initialized yet, as the count of zero says.
            unsafe words.edit(count: &filled) { output in
                while !output.isFull { output.append(Atomic(0)) }
            }
            return words
        }
    }

    extension __QueueDoubleEndedStealing.Slots {

        @inlinable
        internal func write(_ element: Element, at position: Int) {
            let width = Self.width
            let first = (position & mask) &* width
            // SAFETY: `position & mask` is below the number of slots, and `zeros` made `width` words for each slot, so
            // `first + offset` is below the number of words.
            let words = self.words.span(count: self.words.capacity)
            withUnsafeTemporaryAllocation(of: UInt64.self, capacity: width) { copy in
                unsafe copy.initialize(repeating: 0)
                unsafe UnsafeMutableRawBufferPointer(copy).storeBytes(of: element, as: Element.self)
                for offset in copy.indices {
                    unsafe words[unchecked: first &+ offset].store(copy[offset], ordering: .relaxed)
                }
            }
        }

        @inlinable
        internal func read(at position: Int) -> Element {
            let width = Self.width
            let first = (position & mask) &* width
            // SAFETY: `position & mask` is below the number of slots, and `zeros` made `width` words for each slot, so
            // `first + offset` is below the number of words.
            let words = self.words.span(count: self.words.capacity)
            return withUnsafeTemporaryAllocation(of: UInt64.self, capacity: width) { copy in
                for offset in copy.indices {
                    unsafe copy.initializeElement(at: offset, to: words[unchecked: first &+ offset].load(ordering: .relaxed))
                }
                return unsafe UnsafeRawBufferPointer(copy).loadUnaligned(as: Element.self)
            }
        }
    }
#endif
