#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Deque
    import Deque_Stealing
    import Index
    import Queue
    import Testing

    extension Allocations {
        typealias Stealing = Queue<Int>.DoubleEnded.Stealing

        @Test
        func `Deque.Stealing counted by hand`() {
            let deque = Stealing(capacity: Index<Int>.Count(16))
            let thief = deque.thief
            for value in 1...4 { Benchmark.consume(deque.push(value)) }

            Self.record("__QueueDoubleEndedStealing.push(_:)", expected: 0) {
                Benchmark.consume(deque.push(5))
                Benchmark.consume(deque.take())
            }
            Self.record("__QueueDoubleEndedStealing.take()", expected: 0) {
                Benchmark.consume(deque.push(6))
                Benchmark.consume(deque.take())
            }
            Self.record("__QueueDoubleEndedStealing.Thief.steal()", expected: 0) {
                Benchmark.consume(thief.steal())
                Benchmark.consume(deque.push(7))
            }
            Self.record("__QueueDoubleEndedStealing.thief", expected: 0) { Benchmark.consume(deque.thief) }
            Self.record("__QueueDoubleEndedStealing.count", expected: 0) { Benchmark.consume(deque.count) }
            Self.record("__QueueDoubleEndedStealing.isEmpty", expected: 0) { Benchmark.consume(deque.isEmpty) }
            Self.record("__QueueDoubleEndedStealing.capacity", expected: 0) { Benchmark.consume(deque.capacity) }
        }
    }
#endif
