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

            @Test(arguments: [1, 2, 3, 5, 8, 1000])
            func `a deque holds as many elements as its capacity, whatever the number`(number: Int) {
                let deque = Stealing(capacity: Index<Int>.Count(UInt(number)))
                #expect(deque.capacity == Index<Int>.Count(UInt(number)))
                for round in 0..<3 {
                    for value in 0..<number { #expect(deque.push(value + round) == nil) }
                    #expect(deque.push(-1) == -1)
                    #expect(deque.count == deque.capacity)
                    for value in 0..<number { #expect(deque.thief.steal() == .stolen(value + round)) }
                    #expect(deque.count == .zero)
                }
            }

            @Test
            func `a deque without capacity gives every element back`() {
                let deque = Stealing(capacity: .zero)
                #expect(deque.capacity == .zero)
                #expect(deque.push(1) == 1)
                #expect(deque.take() == nil)
                #expect(deque.thief.steal() == .empty)
                #expect(deque.count == .zero)
            }

            @Test(.timeLimit(.minutes(1)), arguments: [UInt(Int.max), UInt(Int.max) + 2, UInt.max])
            func `a capacity that no memory can hold traps in the allocation`(number: UInt) async {
                await #expect(processExitsWith: .failure) { [number] in
                    _ = Stealing(capacity: Index<Int>.Count(number))
                }
            }

            @Test
            func `an owner who found nothing goes on`() {
                let deque = Stealing(capacity: Index<Int>.Count(4))
                #expect(deque.take() == nil)
                let isEmpty = deque.isEmpty
                #expect(isEmpty)
                #expect(deque.push(1) == nil)
                #expect(deque.count == Index<Int>.Count(1))
                #expect(deque.thief.steal() == .stolen(1))
                #expect(deque.take() == nil)
                #expect(deque.push(2) == nil)
                #expect(deque.take() == 2)
            }

            @Test
            func `an element of any size comes back whole`() {
                let bytes = __QueueDoubleEndedStealing<UInt8>(capacity: Index<UInt8>.Count(3))
                let wide = __QueueDoubleEndedStealing<Wide>(capacity: Index<Wide>.Count(3))
                for value in 0..<20 {
                    #expect(bytes.push(UInt8(value)) == nil)
                    #expect(bytes.push(UInt8(255 - value)) == nil)
                    #expect(bytes.take() == UInt8(255 - value))
                    #expect(bytes.thief.steal() == .stolen(UInt8(value)))
                    #expect(wide.push(Wide(value)) == nil)
                    #expect(wide.push(Wide(-value)) == nil)
                    #expect(wide.take() == Wide(-value))
                    #expect(wide.thief.steal() == .stolen(Wide(value)))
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

        struct Wide: BitwiseCopyable, Equatable {
            let first: Int
            let second: Int
            let last: UInt8

            init(_ value: Int) {
                self.first = value
                self.second = ~value
                self.last = UInt8(truncatingIfNeeded: value)
            }
        }

        @Suite
        struct Integration {
            @Test(.timeLimit(.minutes(1)))
            func `the last element goes to the owner or to a thief, never to both`() async {
                let rounds = 300_000
                let deque = __QueueDoubleEndedStealing<Wide>(capacity: Index<Wide>.Count(2))
                let finished = Finished()
                var thieves: [Task<[Wide], Never>] = []
                for _ in 0..<2 {
                    let thief = deque.thief
                    thieves.append(
                        Task.detached {
                            var stolen: [Wide] = []
                            while true {
                                switch thief.steal() {
                                case .stolen(let element):
                                    stolen.append(element)

                                case .lost:
                                    continue

                                case .empty:
                                    if finished.flag.load(ordering: .acquiring) { return stolen }
                                }
                            }
                        }
                    )
                }
                var all: [Wide] = []
                for value in 0..<rounds {
                    if deque.push(Wide(value)) != nil { Issue.record("a deque with room gave an element back") }
                    if let element = deque.take() { all.append(element) }
                }
                finished.flag.store(true, ordering: .releasing)
                for thief in thieves { all += await thief.value }
                #expect(all.sorted { $0.first < $1.first } == (0..<rounds).map(Wide.init))
            }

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
