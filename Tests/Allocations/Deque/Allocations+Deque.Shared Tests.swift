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

    private typealias Ring = Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Ring
    private typealias Shared = __QueueDoubleEnded<Buffer<Ring>.Shared>

    extension Allocations {

        // CEILING: A shared deque holds its ring's storage and the box its copies share.
        @Test
        func `Deque init shared minimum capacity by hand`() {
            Self.record(
                "__QueueDoubleEnded.init(minimumCapacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 2
            ) {
                let made = Shared(minimumCapacity: .init(clamping: 4))
                Benchmark.consume(made.capacity)
            }
        }
    }
#endif
