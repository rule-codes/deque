#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Buffer
    import Buffer_Ring
    import Buffer_Sharing
    import Deque
    import Index
    import Memory
    import Storage
    import Testing

    extension Allocations {
        typealias Ring = Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Ring
        typealias Growing = Deque<Ring>
        typealias Shared = Deque<Buffer<Ring>.Shared>
        typealias Bounded = Deque<Ring.Bounded>
        typealias SharedBounded = Deque<Buffer<Ring.Bounded>.Shared>

        @Test
        func `Deque counted by hand`() {
            let sixteen = Index<Int>.Count(16)
            var growing = Growing(minimumCapacity: .init(clamping: sixteen))
            var shared = Shared(minimumCapacity: .init(clamping: sixteen))
            var bounded = Bounded(capacity: .init(clamping: sixteen))
            var sharedBounded = SharedBounded(capacity: .init(clamping: sixteen))
            for value in 1...4 {
                growing.push(value, to: .back)
                shared.push(value, to: .back)
                _ = bounded.push(value, to: .back)
                _ = sharedBounded.push(value, to: .back)
            }
            var other = Shared(minimumCapacity: .init(clamping: sixteen))
            for value in 1...4 { other.push(value, to: .back) }

            Self.record(
                "__QueueDoubleEnded.init(capacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded",
                expected: 1
            ) {
                Benchmark.consume(Bounded(capacity: .init(clamping: sixteen)).count)
            }
            Self.record(
                "__QueueDoubleEnded.init(capacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared",
                expected: 2
            ) {
                Benchmark.consume(SharedBounded(capacity: .init(clamping: sixteen)).count)
            }
            Self.record(
                "__QueueDoubleEnded.push(_: E, to: Buffer.Position) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 0
            ) {
                growing.push(5, to: .front)
                _ = growing.pop(from: .front)
            }
            Self.record(
                "__QueueDoubleEnded.push(_: E, to: Buffer.Position) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 0
            ) {
                shared.push(5, to: .front)
                _ = shared.pop(from: .front)
            }
            Self.record(
                "__QueueDoubleEnded.push(_: E, to: Buffer.Position) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded",
                expected: 0
            ) {
                Benchmark.consume(bounded.push(5, to: .front))
                _ = bounded.pop(from: .front)
            }
            Self.record(
                "__QueueDoubleEnded.push(_: E, to: Buffer.Position) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared",
                expected: 0
            ) {
                Benchmark.consume(sharedBounded.push(5, to: .front))
                _ = sharedBounded.pop(from: .front)
            }
            Self.record(
                "__QueueDoubleEnded.insert(_: E, at: Index::Index<E>) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 0
            ) {
                _ = growing.insert(5, at: 1)
                _ = growing.remove(at: 1)
            }
            Self.record(
                "__QueueDoubleEnded.insert(_: E, at: Index::Index<E>) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 0
            ) {
                _ = shared.insert(5, at: 1)
                _ = shared.remove(at: 1)
            }
            Self.record(
                "__QueueDoubleEnded.insert(_: E, at: Index::Index<E>) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded",
                expected: 0
            ) {
                Benchmark.consume(bounded.insert(5, at: 1))
                _ = bounded.remove(at: 1)
            }
            Self.record(
                "__QueueDoubleEnded.insert(_: E, at: Index::Index<E>) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared",
                expected: 0
            ) {
                Benchmark.consume(sharedBounded.insert(5, at: 1))
                _ = sharedBounded.remove(at: 1)
            }
            Self.record(
                "__QueueDoubleEnded.remove(at: Index::Index<E>) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 0
            ) {
                _ = growing.insert(6, at: 1)
                Benchmark.consume(growing.remove(at: 1))
            }
            Self.record(
                "__QueueDoubleEnded.remove(at: Index::Index<E>) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 0
            ) {
                _ = shared.insert(6, at: 1)
                Benchmark.consume(shared.remove(at: 1))
            }
            Self.record(
                "__QueueDoubleEnded.remove(at: Index::Index<E>) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded",
                expected: 0
            ) {
                _ = bounded.insert(6, at: 1)
                Benchmark.consume(bounded.remove(at: 1))
            }
            Self.record(
                "__QueueDoubleEnded.remove(at: Index::Index<E>) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared",
                expected: 0
            ) {
                _ = sharedBounded.insert(6, at: 1)
                Benchmark.consume(sharedBounded.remove(at: 1))
            }
            Self.record(
                "__QueueDoubleEnded.remove(range: Swift.Range<Index::Index<E>>) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 0
            ) {
                _ = growing.insert(7, at: 1)
                _ = growing.remove(range: 1..<2)
            }
            Self.record(
                "__QueueDoubleEnded.remove(range: Swift.Range<Index::Index<E>>) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 0
            ) {
                _ = shared.insert(7, at: 1)
                _ = shared.remove(range: 1..<2)
            }
            Self.record(
                "__QueueDoubleEnded.remove(range: Swift.Range<Index::Index<E>>) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded",
                expected: 0
            ) {
                _ = bounded.insert(7, at: 1)
                _ = bounded.remove(range: 1..<2)
            }
            Self.record(
                "__QueueDoubleEnded.remove(range: Swift.Range<Index::Index<E>>) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared",
                expected: 0
            ) {
                _ = sharedBounded.insert(7, at: 1)
                _ = sharedBounded.remove(range: 1..<2)
            }
            Self.record("__QueueDoubleEnded.pop(from:)", expected: 0) {
                growing.push(6, to: .back)
                Benchmark.consume(growing.pop(from: .back))
                shared.push(6, to: .back)
                Benchmark.consume(shared.pop(from: .back))
            }
            Self.record("__QueueDoubleEnded.subscript(_:)", expected: 0) {
                growing[1] += 1
                shared[1] += 1
                Benchmark.consume(bounded[1])
                Benchmark.consume(sharedBounded[1])
            }
            Self.record("__QueueDoubleEnded.take(from:)", expected: 0) {
                growing.push(7, to: .back)
                Benchmark.consume(growing.take(from: .back))
            }
            Self.record("__QueueDoubleEnded.peek(at:_:)", expected: 0) {
                Benchmark.consume(growing.peek(at: .front) { $0 + 1 })
                Benchmark.consume(shared.peek(at: .back) { $0 + 1 })
            }
            Self.record("__QueueDoubleEnded.peek(at:)", expected: 0) {
                Benchmark.consume(growing.peek(at: .front))
                Benchmark.consume(bounded.peek(at: .back))
            }
            Self.record("__QueueDoubleEnded.forEach(_:)", expected: 0) {
                var sum = 0
                growing.forEach { sum += $0 }
                shared.forEach { sum += $0 }
                Benchmark.consume(sum)
            }
            Self.record("__QueueDoubleEnded.drain(_:)", expected: 0) {
                var sum = 0
                bounded.drain { sum += $0 }
                for value in 1...4 { _ = bounded.push(value, to: .back) }
                Benchmark.consume(sum)
            }
            Self.record("__QueueDoubleEnded.count", expected: 0) { Benchmark.consume(growing.count) }
            Self.record("__QueueDoubleEnded.isEmpty", expected: 0) { Benchmark.consume(shared.isEmpty) }
            Self.record("__QueueDoubleEnded.capacity", expected: 0) { Benchmark.consume(bounded.capacity) }
            Self.record("__QueueDoubleEnded.freeCapacity", expected: 0) {
                Benchmark.consume(sharedBounded.freeCapacity)
            }
            Self.record(
                "__QueueDoubleEnded.reserve(minimum: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 0
            ) {
                growing.reserve(minimum: .init(clamping: sixteen))
            }
            Self.record(
                "__QueueDoubleEnded.reserve(minimum: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 0
            ) {
                shared.reserve(minimum: .init(clamping: sixteen))
            }
            Self.record(
                "__QueueDoubleEnded.removeAll(capacity: Buffer.Retention) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 0
            ) {
                growing.removeAll(capacity: .kept)
                growing.push(1, to: .back)
            }
            Self.record(
                "__QueueDoubleEnded.removeAll(capacity: Buffer.Retention) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 0
            ) {
                shared.removeAll(capacity: .kept)
                shared.push(1, to: .back)
            }
            Self.record(
                "__QueueDoubleEnded.removeAll() where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded",
                expected: 0
            ) {
                bounded.removeAll()
                _ = bounded.push(1, to: .back)
            }
            Self.record(
                "__QueueDoubleEnded.removeAll() where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared",
                expected: 0
            ) {
                sharedBounded.removeAll()
                _ = sharedBounded.push(1, to: .back)
            }
            Self.record(
                "__QueueDoubleEnded.clone() where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 1
            ) {
                Benchmark.consume(growing.clone().count)
            }
            Self.record(
                "__QueueDoubleEnded.clone() where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded",
                expected: 1
            ) {
                Benchmark.consume(bounded.clone().count)
            }
            Self.record(
                "__QueueDoubleEnded.clone() where S: Copyable, S: Store.`Protocol`",
                expected: 2
            ) {
                Benchmark.consume(other.clone().count)
            }
            Self.record("__QueueDoubleEnded.==(_:_:)", expected: 0) { Benchmark.consume(shared == other) }
            Self.record("__QueueDoubleEnded.hash(into:)", expected: 0) {
                var hasher = Hasher()
                shared.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("__QueueDoubleEnded.take()", expected: 1) {
                Benchmark.consume(Growing(minimumCapacity: .init(clamping: .zero)).take().count)
            }
        }
    }
#endif
