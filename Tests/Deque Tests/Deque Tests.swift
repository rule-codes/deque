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
                makeEmpty: { GrowableRing<Int>(minimumCapacity: Index<Int>.Count(4)) },
                element: { $0 }
            )
            #expect(violations.isEmpty, "\(violations)")
        }

        @Test
        func `the direct bounded-ring column obeys the seam ledger laws`() {
            let violations = Seam.Ledger.violations(
                makeEmpty: { BoundedRing<Int>(minimumCapacity: Index<Int>.Count(4)) },
                element: { $0 }
            )
            #expect(violations.isEmpty, "\(violations)")
        }

        @Test
        func `the shared growable-ring column obeys the seam ledger laws`() {
            let violations = Seam.Ledger.violations(
                makeEmpty: {
                    Buffer<GrowableRing<Int>>.Shared(GrowableRing<Int>(minimumCapacity: Index<Int>.Count(4)))
                },
                element: { $0 }
            )
            #expect(violations.isEmpty, "\(violations)")
        }

        @Test
        func `the shared bounded-ring column obeys the seam ledger laws`() {
            let violations = Seam.Ledger.violations(
                makeEmpty: { Buffer<BoundedRing<Int>>.Shared(BoundedRing<Int>(minimumCapacity: Index<Int>.Count(4))) },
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
            var d = MoveDeque<Int>(minimumCapacity: 4)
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
            var d = MoveDeque<Int>(minimumCapacity: 4)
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
            var d = FixedDeque<Int>(capacity: 2)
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
            var d = MoveDeque<Int>(minimumCapacity: 2)
            d.push(1, to: .back)
            d.reserve(minimum: Index<Int>.Count(8))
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
        func `clone and removeAll of the bounded column leave the other copy alone`() {
            var d = FixedDeque<Int>(capacity: 4)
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
            var d = MoveDeque<Int>(minimumCapacity: 4)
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
            var d1 = CoWDeque<Int>(minimumCapacity: 4)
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
            var d1 = CoWDeque<Int>(minimumCapacity: 4)
            d1.push(1, to: .back)
            d1.push(2, to: .back)
            let d2 = d1
            let popped = d1.pop(from: .back)
            #expect(popped == 2)
            let theirs = d2.count
            #expect(theirs == Index<Int>.Count(2))

            var x = CoWDeque<Int>(minimumCapacity: 2)
            x.push(1, to: .back)
            var y = CoWDeque<Int>(minimumCapacity: 8)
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
            var x = CoWDeque<Int>(minimumCapacity: 2)
            x.push(2, to: .back)
            x.push(1, to: .front)
            var y = CoWDeque<Int>(minimumCapacity: 8)
            y.push(1, to: .back)
            y.push(2, to: .back)
            #expect(x == y)
            #expect(x.hashValue == y.hashValue)
        }

        @Test
        func `reserve detaches and keeps the elements of both siblings`() {
            var a = CoWDeque<Int>(minimumCapacity: 2)
            a.push(1, to: .back)
            let b = a
            a.reserve(minimum: Index<Int>.Count(64))
            #expect(a.capacity >= Index<Int>.Count(64))
            #expect(b.capacity < Index<Int>.Count(64))
            #expect(a == b)
        }

        @Test
        func `removeAll empties a unique box in place and leaves a sibling untouched`() {
            var a = CoWDeque<Int>(minimumCapacity: 32)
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
        func `the shared bounded column refuses a push when full and detaches from its sibling`() {
            var a = FixedCoWDeque<Int>(capacity: 2)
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
    @Suite(.serialized)
    struct `Deque Teardown Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `move-only elements at both ends tear down exactly once`() {
            DequeProbe.reset()
            do {
                var d = MoveDeque<DequeItem>(minimumCapacity: 4)
                d.push(DequeItem(2), to: .back)
                d.push(DequeItem(1), to: .front)
                d.push(DequeItem(3), to: .back)
                if let front = d.pop(from: .front) {
                    let id = front.id
                    #expect(id == 1)
                } else {
                    Issue.record("expected the front element")
                }
                let mid = DequeProbe.destroyedSorted
                #expect(mid == [1])
            }
            let all = DequeProbe.destroyedSorted
            #expect(all == [1, 2, 3])
        }

        @Test
        func `the boxed lane tears down via the box drain`() {
            DequeProbe2.reset()
            do {
                var d = Deque<Buffer<GrowableRing<DequeItem2>>.Shared>(
                    minimumCapacity: 2
                )
                d.push(DequeItem2(7), to: .back)
                d.push(DequeItem2(8), to: .front)
                let n = d.count
                #expect(n == Index<DequeItem2>.Count(2))
            }
            let all = DequeProbe2.destroyedSorted
            #expect(all == [7, 8])
        }

        @Test
        func `the boxed bounded lane tears down via the box drain`() {
            DequeProbe2.reset()
            do {
                var d = FixedCoWDeque<DequeItem2>(capacity: 2)
                let first = d.push(DequeItem2(7), to: .back) == nil
                let second = d.push(DequeItem2(8), to: .front) == nil
                #expect(first)
                #expect(second)
            }
            let all = DequeProbe2.destroyedSorted
            #expect(all == [7, 8])
        }
    }
}

private struct DequeItem: ~Copyable {
    let id: Int
    init(_ id: Int) { self.id = id }
    deinit { DequeProbe.recordDestroy(id) }
}

private enum DequeProbe {
}

extension DequeProbe {

    // WHY: a test probe that records each deinit; only the tests of the `.serialized` suites in this file write it.
    nonisolated(unsafe) static var _destroyed: [Int] = []
    static func reset() { unsafe _destroyed = [] }
    static func recordDestroy(_ id: Int) { unsafe _destroyed.append(id) }
    static var destroyedSorted: [Int] { unsafe _destroyed.sorted() }
}

private struct DequeItem2: ~Copyable {
    let id: Int
    init(_ id: Int) { self.id = id }
    deinit { DequeProbe2.recordDestroy(id) }
}

private enum DequeProbe2 {
}

extension DequeProbe2 {

    // WHY: a test probe that records each deinit; only the tests of the `.serialized` suites in this file write it.
    nonisolated(unsafe) static var _destroyed: [Int] = []
    static func reset() { unsafe _destroyed = [] }
    static func recordDestroy(_ id: Int) { unsafe _destroyed.append(id) }
    static var destroyedSorted: [Int] { unsafe _destroyed.sorted() }
}

extension `Deque Tests` {
    @Suite
    struct `Deque Sendable Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `sendable composes through the columns`() {
            let a = MoveDeque<Int>(minimumCapacity: 1)
            requireSendable(a)
            let b = CoWDeque<Int>(minimumCapacity: 1)
            requireSendable(b)
            #expect(Bool(true))
        }
    }
}

private func requireSendable<T: Sendable & ~Copyable>(_ value: borrowing T) {}
