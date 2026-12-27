import Buffer
import Buffer_Ring
import Buffer_Sharing
import Buffer_Test_Support
import Deque
import Index
import Memory
import Ordinal
import Storage
import Store
import Tagged
import Testing

private typealias Ring<E: ~Copyable> = Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring
private typealias Growing<E: ~Copyable> = Deque<Ring<E>>
private typealias Shared<E: ~Copyable> = Deque<Buffer<Ring<E>>.Shared>
private typealias Fixed<E: ~Copyable> = Deque<Ring<E>.Bounded>
private typealias SharedFixed<E: ~Copyable> = Deque<Buffer<Ring<E>.Bounded>.Shared>
private typealias Tracked = Model.Element.Tracked

private func index<E: ~Copyable & ~Escapable>(_ number: Int, of _: E.Type = E.self) -> Index<E> {
    Index<E>(_unchecked: Ordinal(UInt(number)))
}

private func elements<S: Store.`Protocol` & Buffer.`Protocol` & ~Copyable>(
    _ deque: borrowing Deque<S>
) -> [Int] where S.Element == Int {
    var seen: [Int] = []
    deque.forEach { seen.append($0) }
    return seen
}

private func follow<S: Store.`Protocol` & Buffer.`Protocol` & ~Copyable>(
    seed: UInt64,
    limit: Int? = nil,
    _ deque: consuming Deque<S>,
    insert: (inout Deque<S>, Int, Index<Int>) -> Int?,
    remove: (inout Deque<S>, Index<Int>) -> Int,
    removeRange: (inout Deque<S>, Swift.Range<Index<Int>>) -> Void,
    afterEach: (borrowing Deque<S>, [Int]) -> Void = { _, _ in }
) where S.Element == Int {
    var random = Model.Random(seed: seed)
    var deque = deque
    var model: [Int] = []
    func below(_ bound: Int) -> Int { Int(random.below(.init(UInt(bound))).rawValue) }
    for step in 0..<1_000 {
        let count = model.count
        let draw = below(100)
        if draw < 50 || count == 0 {
            let position = below(count + 1)
            let refused = insert(&deque, step, index(position))
            if count == limit {
                #expect(refused == step)
            } else {
                #expect(refused == nil)
                model.insert(step, at: position)
            }
        } else if draw < 80 {
            let position = below(count)
            let removed = remove(&deque, index(position))
            #expect(removed == model.remove(at: position))
        } else if draw < 90 {
            let position = below(count)
            deque[index(position)] += 10_000
            model[position] += 10_000
            let read = deque[index(position)]
            #expect(read == model[position])
        } else {
            let lower = below(count + 1)
            let upper = lower + below(min(8, count - lower) + 1)
            removeRange(&deque, index(lower)..<index(upper))
            model.removeSubrange(lower..<upper)
        }
        let seen = elements(deque)
        #expect(seen == model)
        afterEach(deque, model)
    }
}

@Suite
struct `Deque Position Tests` {

    @Test(arguments: Model.seeds(default: [0x1, 0xD0_0D, 0xBEE_F00D]))
    func `the growing deque follows an array`(seed: UInt64) {
        follow(
            seed: seed,
            Growing<Int>(),
            insert: {
                $0.insert($1, at: $2)
                return nil
            },
            remove: { $0.remove(at: $1) },
            removeRange: { $0.remove(range: $1) }
        )
    }

    @Test(arguments: Model.seeds(default: [0x2, 0xD0_0D, 0xBEE_F00D]))
    func `the bounded deque follows an array and gives back what does not fit`(seed: UInt64) {
        let deque = Fixed<Int>(capacity: 9)
        let limit = Int(deque.capacity.underlying.rawValue)
        follow(
            seed: seed,
            limit: limit,
            deque,
            insert: { $0.insert($1, at: $2) },
            remove: { $0.remove(at: $1) },
            removeRange: { $0.remove(range: $1) }
        )
    }

    @Test(arguments: Model.seeds(default: [0x3, 0xD0_0D, 0xBEE_F00D]))
    func `a copy of the shared deque keeps its elements through every later write`(seed: UInt64) {
        var sibling = Shared<Int>()
        var expected: [Int] = []
        follow(
            seed: seed,
            Shared<Int>(),
            insert: {
                $0.insert($1, at: $2)
                return nil
            },
            remove: { $0.remove(at: $1) },
            removeRange: { $0.remove(range: $1) },
            afterEach: { deque, model in
                #expect(elements(sibling) == expected)
                sibling = copy deque
                expected = model
            }
        )
    }

    @Test(arguments: Model.seeds(default: [0x4, 0xD0_0D, 0xBEE_F00D]))
    func `a copy of the shared bounded deque keeps its elements through every later write`(seed: UInt64) {
        let deque = SharedFixed<Int>(capacity: 9)
        var sibling = deque
        var expected: [Int] = []
        follow(
            seed: seed,
            limit: Int(deque.capacity.underlying.rawValue),
            deque,
            insert: { $0.insert($1, at: $2) },
            remove: { $0.remove(at: $1) },
            removeRange: { $0.remove(range: $1) },
            afterEach: { deque, model in
                #expect(elements(sibling) == expected)
                sibling = copy deque
                expected = model
            }
        )
    }

    @Test
    func `move-only elements are read by borrow and destroyed once`() {
        let census = Model.Census()
        do {
            var growing = Growing<Tracked>()
            var shared = Shared<Tracked>()
            for id in 0..<6 {
                growing.insert(Tracked(id: Ordinal(UInt(id)), census: census), at: index(id / 2))
                shared.insert(Tracked(id: Ordinal(UInt(id)), census: census), at: index(id / 2))
            }
            let first = growing[index(2)].id
            let second = shared[index(2)].id
            #expect(first == 5)
            #expect(second == 5)
            #expect(census.died.isEmpty)
            let removed = growing.remove(at: index(2)).id
            #expect(removed == 5)
            #expect(census.died.count == 1)
            shared.remove(range: index(1)..<index(4))
            #expect(census.died.count == 4)
        }
        #expect(census.isExact)
    }
}

@Suite
struct `Deque Position Refusal Tests` {

    @Test(.timeLimit(.minutes(1)))
    func `insert past the count traps`() async {
        await #expect(processExitsWith: .failure) {
            var deque = Deque<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Ring>()
            deque.insert(1, at: Index<Int>(_unchecked: Ordinal(1)))
        }
    }

    @Test(.timeLimit(.minutes(1)))
    func `remove at the count traps`() async {
        await #expect(processExitsWith: .failure) {
            var deque = Deque<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Ring>()
            deque.push(1, to: .back)
            _ = deque.remove(at: Index<Int>(_unchecked: Ordinal(1)))
        }
    }

    @Test(.timeLimit(.minutes(1)))
    func `remove of a range past the count traps`() async {
        await #expect(processExitsWith: .failure) {
            var deque = Deque<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Ring>()
            deque.push(1, to: .back)
            deque.remove(range: Index<Int>(_unchecked: Ordinal(0))..<Index<Int>(_unchecked: Ordinal(2)))
        }
    }

    @Test
    func `a fixed deque hands back what it cannot insert`() {
        var deque = Deque<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Ring.Bounded>(capacity: 2)
        #expect(deque.insert(1, at: Index<Int>(_unchecked: Ordinal(1))) == 1)
        #expect(deque.count == 0)
    }
}
