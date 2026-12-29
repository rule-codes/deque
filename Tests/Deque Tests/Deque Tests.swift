import Buffer
import Buffer_Ring
import Buffer_Sharing
import Buffer_Test_Support
import Deque
import Index
import Memory
import Ordinal
import Storage
import Tagged
import Testing

private typealias HeapStorage<E: ~Copyable> =
    Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>

private typealias GrowableRing<E: ~Copyable> = Buffer<HeapStorage<E>>.Ring
private typealias BoundedRing<E: ~Copyable> = Buffer<HeapStorage<E>>.Ring.Bounded

private typealias MoveDeque<E: ~Copyable> = Deque<GrowableRing<E>>
private typealias CoWDeque<E: ~Copyable> = Deque<Buffer<GrowableRing<E>>.Shared>
private typealias FixedDeque<E: ~Copyable> = Deque<BoundedRing<E>>
private typealias FixedCoWDeque<E: ~Copyable> = Deque<Buffer<BoundedRing<E>>.Shared>

private typealias Tracked = Model.Element.Tracked

enum `Deque Tests` {}

extension `Deque Tests` {
    @Suite
    struct `Deque Column Law Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `the direct growable-ring column obeys the seam ledger laws`() {
            let violations = Seam.Ledger.violations(
                makeEmpty: { GrowableRing<Int>(minimumCapacity: .init(clamping: 4)) },
                element: { $0 }
            )
            #expect(violations.isEmpty, "\(violations)")
        }

        @Test
        func `the direct bounded-ring column obeys the seam ledger laws`() {
            let violations = Seam.Ledger.violations(
                makeEmpty: { BoundedRing<Int>(minimumCapacity: .init(clamping: 4)) },
                element: { $0 }
            )
            #expect(violations.isEmpty, "\(violations)")
        }

        @Test
        func `the shared growable-ring column obeys the seam ledger laws`() {
            let violations = Seam.Ledger.violations(
                makeEmpty: {
                    Buffer<GrowableRing<Int>>.Shared(GrowableRing<Int>(minimumCapacity: .init(clamping: 4)))
                },
                element: { $0 }
            )
            #expect(violations.isEmpty, "\(violations)")
        }

        @Test
        func `the shared bounded-ring column obeys the seam ledger laws`() {
            let violations = Seam.Ledger.violations(
                makeEmpty: { Buffer<BoundedRing<Int>>.Shared(BoundedRing<Int>(minimumCapacity: .init(clamping: 4))) },
                element: { $0 }
            )
            #expect(violations.isEmpty, "\(violations)")
        }
    }
}

extension `Deque Tests` {
    @Suite(.serialized)
    struct `Deque Core Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `pushes and pops at both ends; wrap-safe order`() {
            var d = MoveDeque<Int>(minimumCapacity: .init(clamping: 4))
            d.push(2, to: .back)
            d.push(1, to: .front)
            d.push(3, to: .back)
            let n = d.count
            #expect(n == Index<Int>.Count(3))
            let front = d.pop(from: .front)
            #expect(front == 1)
            let back = d.pop(from: .back)
            #expect(back == 3)
            let mid = d.pop(from: .front)
            #expect(mid == 2)
            let empty = d.pop(from: .back)
            #expect(empty == nil)
        }

        @Test
        func `peek at both ends; take aliases pop; forEach walks front-to-back`() {
            var d = MoveDeque<Int>(minimumCapacity: .init(clamping: 4))
            d.push(10, to: .back)
            d.push(20, to: .back)
            d.push(5, to: .front)
            let f = d.peek(at: .front)
            #expect(f == 5)
            let b = d.peek(at: .back)
            #expect(b == 20)
            let doubled = d.peek(at: .front) { $0 * 2 }
            #expect(doubled == 10)
            var walked: [Int] = []
            d.forEach { walked.append($0) }
            #expect(walked == [5, 10, 20])
            let taken = d.take(from: .back)
            #expect(taken == 20)
            var seen: [Int] = []
            d.drain { seen.append($0) }
            #expect(seen == [5, 10])
        }

        @Test
        func `the bounded column carries the fixed contract at both ends`() {
            var d = FixedDeque<Int>(capacity: .init(clamping: 2))
            let first = d.push(1, to: .back)
            #expect(first == nil)
            let second = d.push(0, to: .front)
            #expect(second == nil)
            let refusedBack = d.push(9, to: .back)
            #expect(refusedBack == 9)
            let refusedFront = d.push(8, to: .front)
            #expect(refusedFront == 8)
            let front = d.pop(from: .front)
            #expect(front == 0)
            let accepted = d.push(2, to: .back)
            #expect(accepted == nil)
            var seen: [Int] = []
            d.drain { seen.append($0) }
            #expect(seen == [1, 2])
        }

        @Test
        func `clear and reserve reshape; clone detaches the direct column`() {
            var d = MoveDeque<Int>(minimumCapacity: .init(clamping: 2))
            d.push(1, to: .back)
            d.reserve(minimum: .init(clamping: 8))
            let grown = d.capacity >= Index<Int>.Count(8)
            #expect(grown)
            var c = d.clone()
            _ = c.pop(from: .front)
            let mine = d.count
            let theirs = c.count
            #expect(mine == Index<Int>.Count(1))
            #expect(theirs == Index<Int>.Count(0))
            d.removeAll(capacity: .kept)
            let isEmpty = d.isEmpty
            #expect(isEmpty)
        }

        @Test
        func `an empty deque has nothing to peek at`() {
            let d = MoveDeque<Int>(minimumCapacity: .init(clamping: 4))
            let front = d.peek(at: .front)
            let back = d.peek(at: .back)
            #expect(front == nil)
            #expect(back == nil)
        }

        @Test
        func `removeAll keeps the capacity or releases it, as asked`() {
            var d = MoveDeque<Int>(minimumCapacity: .init(clamping: 32))
            let reserved = d.capacity
            d.push(1, to: .back)
            d.removeAll(capacity: .kept)
            let keptCount = d.count
            let kept = d.capacity
            #expect(keptCount == .zero)
            #expect(kept == reserved)
            d.push(1, to: .back)
            d.removeAll(capacity: .released)
            let releasedCount = d.count
            let released = d.capacity
            #expect(releasedCount == .zero)
            #expect(released < reserved)
        }

        @Test
        func `clone and removeAll of the bounded column leave the other copy alone`() {
            var d = FixedDeque<Int>(capacity: .init(clamping: 4))
            _ = d.push(1, to: .back)
            _ = d.push(2, to: .back)
            let c = d.clone()
            let capacity = d.capacity
            d.removeAll()
            let isEmpty = d.isEmpty
            let free = d.freeCapacity
            #expect(isEmpty)
            #expect(free == capacity)
            var kept: [Int] = []
            c.forEach { kept.append($0) }
            #expect(kept == [1, 2])
            let cloneFree = c.freeCapacity
            #expect(cloneFree == c.capacity.subtract.saturating(Index<Int>.Count(2)))
        }

        @Test
        func `take gives back the column with its elements in order`() {
            var d = MoveDeque<Int>(minimumCapacity: .init(clamping: 4))
            d.push(2, to: .back)
            d.push(1, to: .front)
            var rebuilt = MoveDeque<Int>(store: d.take())
            var seen: [Int] = []
            rebuilt.drain { seen.append($0) }
            #expect(seen == [1, 2])
        }
    }
}

extension `Deque Tests` {
    @Suite(.serialized)
    struct `Deque CoW Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `pushes at both ends detach from siblings through the box`() {
            var d1 = CoWDeque<Int>(minimumCapacity: .init(clamping: 4))
            d1.push(2, to: .back)
            let d2 = d1
            d1.push(1, to: .front)
            let mine = d1.count
            let theirs = d2.count
            #expect(mine == Index<Int>.Count(2))
            #expect(theirs == Index<Int>.Count(1))
            let myFront = d1.peek(at: .front)
            #expect(myFront == 1)
            let theirFront = d2.peek(at: .front)
            #expect(theirFront == 2)
        }

        @Test
        func `pops detach; generic clone always detaches; carriers chain via S5`() {
            var d1 = CoWDeque<Int>(minimumCapacity: .init(clamping: 4))
            d1.push(1, to: .back)
            d1.push(2, to: .back)
            let d2 = d1
            let popped = d1.pop(from: .back)
            #expect(popped == 2)
            let theirs = d2.count
            #expect(theirs == Index<Int>.Count(2))

            var x = CoWDeque<Int>(minimumCapacity: .init(clamping: 2))
            x.push(1, to: .back)
            var y = CoWDeque<Int>(minimumCapacity: .init(clamping: 8))
            y.push(1, to: .back)
            #expect(x == y)
            y.push(2, to: .back)
            #expect(x != y)

            var c = x.clone()
            _ = c.pop(from: .front)
            let xCount = x.count
            #expect(xCount == Index<Int>.Count(1))
        }

        @Test
        func `equal deques of different capacity hash alike`() {
            var x = CoWDeque<Int>(minimumCapacity: .init(clamping: 2))
            x.push(2, to: .back)
            x.push(1, to: .front)
            var y = CoWDeque<Int>(minimumCapacity: .init(clamping: 8))
            y.push(1, to: .back)
            y.push(2, to: .back)
            #expect(x == y)
            #expect(x.hashValue == y.hashValue)
        }

        @Test
        func `reserve detaches and keeps the elements of both siblings`() {
            var a = CoWDeque<Int>(minimumCapacity: .init(clamping: 2))
            a.push(1, to: .back)
            let b = a
            a.reserve(minimum: .init(clamping: 64))
            #expect(a.capacity >= Index<Int>.Count(64))
            #expect(b.capacity < Index<Int>.Count(64))
            #expect(a == b)
        }

        @Test
        func `removeAll empties a unique box in place and leaves a sibling untouched`() {
            var a = CoWDeque<Int>(minimumCapacity: .init(clamping: 32))
            a.push(1, to: .back)
            let reserved = a.capacity
            a.removeAll()
            #expect(a.isEmpty)
            #expect(a.capacity == reserved)

            a.push(2, to: .back)
            let b = a
            a.removeAll(capacity: .released)
            #expect(a.isEmpty)
            #expect(a.capacity < reserved)
            #expect(b.peek(at: .front) == 2)
        }

        @Test
        func `removeAll keeps the capacity while a sibling holds the elements`() {
            var a = CoWDeque<Int>(minimumCapacity: .init(clamping: 32))
            let reserved = a.capacity
            a.push(1, to: .back)
            let b = a
            a.removeAll(capacity: .kept)
            #expect(a.isEmpty)
            #expect(a.capacity == reserved)
            #expect(b.peek(at: .front) == 1)
        }

        @Test
        func `a deque without siblings releases its capacity when asked`() {
            var a = CoWDeque<Int>(minimumCapacity: .init(clamping: 32))
            let reserved = a.capacity
            a.push(1, to: .back)
            a.removeAll(capacity: .released)
            #expect(a.isEmpty)
            #expect(a.capacity < reserved)
        }

        @Test
        func `a clone shares its storage with no one`() {
            var a = CoWDeque<Int>(minimumCapacity: .init(clamping: 2))
            a.push(1, to: .back)
            var column = a.clone().take()
            let isAlone = column.isUnique
            #expect(isAlone)
            #expect(a.count == Index<Int>.Count(1))
        }

        @Test
        func `drain leaves a sibling its elements`() {
            var a = CoWDeque<Int>(minimumCapacity: .init(clamping: 2))
            a.push(1, to: .back)
            a.push(2, to: .back)
            let b = a
            var seen: [Int] = []
            a.drain { seen.append($0) }
            #expect(seen == [1, 2])
            #expect(a.isEmpty)
            #expect(b.count == Index<Int>.Count(2))
        }

        @Test
        func `the shared bounded column refuses a push when full and detaches from its sibling`() {
            var a = FixedCoWDeque<Int>(capacity: .init(clamping: 2))
            let accepted = a.push(1, to: .back)
            #expect(accepted == nil)
            let b = a
            while a.freeCapacity > .zero { _ = a.push(0, to: .front) }
            let refused = a.push(9, to: .back)
            #expect(refused == 9)
            #expect(a.peek(at: .back) == 1)
            #expect(b.count == Index<Int>.Count(1))

            let c = a
            a.removeAll()
            #expect(a.isEmpty)
            #expect(!c.isEmpty)
            _ = a.push(3, to: .back)
            a.removeAll()
            #expect(a.isEmpty)
        }
    }
}

extension `Deque Tests` {
    @Suite
    struct `Deque Teardown Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `move-only elements at both ends tear down exactly once`() {
            let census = Model.Census()
            do {
                var d = MoveDeque<Tracked>(minimumCapacity: .init(clamping: 4))
                d.push(Tracked(id: 2, census: census), to: .back)
                d.push(Tracked(id: 1, census: census), to: .front)
                d.push(Tracked(id: 3, census: census), to: .back)
                if let front = d.pop(from: .front) {
                    let id = front.id
                    #expect(id == 1)
                } else {
                    Issue.record("expected the front element")
                }
                #expect(census.died == [1])
            }
            #expect(census.died.sorted() == [0, 1, 2])
        }

        @Test
        func `the boxed lane tears down via the box drain`() {
            let census = Model.Census()
            do {
                var d = CoWDeque<Tracked>(minimumCapacity: .init(clamping: 2))
                d.push(Tracked(id: 7, census: census), to: .back)
                d.push(Tracked(id: 8, census: census), to: .front)
                let n = d.count
                #expect(n == Index<Tracked>.Count(2))
            }
            #expect(census.died.sorted() == [0, 1])
        }

        @Test
        func `the boxed bounded lane tears down via the box drain`() {
            let census = Model.Census()
            do {
                var d = FixedCoWDeque<Tracked>(capacity: .init(clamping: 2))
                let first = d.push(Tracked(id: 7, census: census), to: .back) == nil
                let second = d.push(Tracked(id: 8, census: census), to: .front) == nil
                #expect(first)
                #expect(second)
            }
            #expect(census.died.sorted() == [0, 1])
        }
    }
}

extension `Deque Tests` {
    @Suite
    struct `Deque Sendable Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `sendable composes through the columns`() {
            let a = MoveDeque<Int>(minimumCapacity: .init(clamping: 1))
            requireSendable(a)
            let b = CoWDeque<Int>(minimumCapacity: .init(clamping: 1))
            requireSendable(b)
            #expect(Bool(true))
        }
    }
}

private func requireSendable<T: Sendable & ~Copyable>(_ value: borrowing T) {}

private typealias Slots = HeapStorage<Int>.Capacity

extension `Deque Tests` {
    @Suite
    struct `Deque Capacity Tests` {
        @Test
        func `a growing deque refuses a capacity too large for the address space`() {
            #expect(throws: HeapStorage<Int>.Error.self) {
                _ = MoveDeque<Int>(minimumCapacity: try Slots(Index<Int>.Count(UInt.max))).count
            }
            #expect(throws: HeapStorage<Int>.Error.self) {
                var deque = MoveDeque<Int>()
                deque.reserve(minimum: try Slots(Index<Int>.Count(UInt.max)))
            }
        }

        @Test
        func `a shared deque refuses a capacity too large for the address space`() {
            #expect(throws: HeapStorage<Int>.Error.self) {
                _ = CoWDeque<Int>(minimumCapacity: try Slots(Index<Int>.Count(UInt.max))).count
            }
            #expect(throws: HeapStorage<Int>.Error.self) {
                var deque = CoWDeque<Int>()
                deque.reserve(minimum: try Slots(Index<Int>.Count(UInt.max)))
            }
        }

        @Test
        func `a bounded deque refuses a capacity too large for the address space`() {
            #expect(throws: HeapStorage<Int>.Error.self) {
                _ = FixedDeque<Int>(capacity: try Slots(Index<Int>.Count(UInt.max))).count
            }
            #expect(throws: HeapStorage<Int>.Error.self) {
                _ = FixedCoWDeque<Int>(capacity: try Slots(Index<Int>.Count(UInt.max))).count
            }
        }
    }
}
