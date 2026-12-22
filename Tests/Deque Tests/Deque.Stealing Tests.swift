#if Stealing
    import Deque
    import Deque_Stealing
    import Index
    import Queue
    import Synchronization
    import Testing

    enum `Deque.Stealing Tests` {}

    extension `Deque.Stealing Tests` {
        typealias Stealing = Queue<Int>.DoubleEnded.Stealing

        @Suite
        struct Unit {
            @Test
            func `the owner takes last in first out and a thief steals first in first out`() {
                let deque = Stealing(capacity: Index<Int>.Count(8))
                let thief = deque.thief
                for value in 1...4 { #expect(deque.push(value) == nil) }
                #expect(deque.count == Index<Int>.Count(4))
                #expect(deque.take() == 4)
                #expect(thief.steal() == .stolen(1))
                #expect(deque.take() == 3)
                #expect(thief.steal() == .stolen(2))
                #expect(deque.take() == nil)
                #expect(thief.steal() == .empty)
                let empty = deque.isEmpty
                #expect(empty)
            }

            @Test
            func `a full push gives the element back and a freed slot takes it`() {
                let deque = Stealing(capacity: Index<Int>.Count(4))
                #expect(deque.capacity == Index<Int>.Count(4))
                for value in 1...4 { #expect(deque.push(value) == nil) }
                #expect(deque.push(5) == 5)
                #expect(deque.thief.steal() == .stolen(1))
                #expect(deque.push(5) == nil)
                var taken: [Int] = []
                while let value = deque.take() { taken.append(value) }
                #expect(taken == [5, 4, 3, 2])
            }

            @Test(.timeLimit(.minutes(1)))
            func `a capacity that is not a power of two traps`() async {
                await #expect(processExitsWith: .failure) {
                    _ = Stealing(capacity: Index<Int>.Count(3))
                }
            }

            @Test
            func `the ring wraps around many times`() {
                let deque = Stealing(capacity: Index<Int>.Count(2))
                let thief = deque.thief
                for value in 0..<100 {
                    #expect(deque.push(value) == nil)
                    #expect(thief.steal() == .stolen(value))
                }
                #expect(thief.steal() == .empty)
            }
        }
    }

    extension `Deque.Stealing Tests` {

        final class Finished: Sendable {
            let flag = Atomic<Bool>(false)
        }

        @Suite
        struct Integration {
            @Test(.timeLimit(.minutes(1)))
            func `with one owner and several thieves each element leaves once`() async {
                let total = 100_000
                let deque = Stealing(capacity: Index<Int>.Count(64))
                let finished = Finished()
                var thieves: [Task<[Int], Never>] = []
                for _ in 0..<3 {
                    let thief = deque.thief
                    thieves.append(
                        Task.detached {
                            var stolen: [Int] = []
                            while true {
                                switch thief.steal() {
                                case .stolen(let value):
                                    stolen.append(value)

                                case .lost:
                                    continue

                                case .empty:
                                    if finished.flag.load(ordering: .acquiring) { return stolen }
                                }
                            }
                        }
                    )
                }

                var taken: [Int] = []
                for value in 0..<total {
                    while deque.push(value) != nil {
                        if let element = deque.take() { taken.append(element) }
                    }
                    if value % 3 == 0, let element = deque.take() { taken.append(element) }
                }
                while let element = deque.take() { taken.append(element) }
                finished.flag.store(true, ordering: .releasing)

                var all = taken
                for thief in thieves { all += await thief.value }
                #expect(all.count == total)
                #expect(Set(all).count == total)
                #expect(Set(all) == Set(0..<total))
            }
        }
    }
#endif
