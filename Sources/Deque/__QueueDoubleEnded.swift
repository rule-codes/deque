import Affine
public import Buffer
public import Buffer_Ring
public import Buffer_Sharing
public import Index
public import Memory
import Ordinal
public import Storage
public import Store

@_documentation(visibility: public)
@frozen
public struct __QueueDoubleEnded<S: ~Copyable>: ~Copyable {

    @usableFromInline
    package var store: S

    @inlinable
    public init(store: consuming S) {
        self.store = store
    }
}

extension __QueueDoubleEnded where S: ~Copyable {
    @inlinable
    public consuming func take() -> S {
        store
    }
}

extension __QueueDoubleEnded: Copyable where S: Copyable {}

extension __QueueDoubleEnded: Sendable where S: Sendable & ~Copyable {}

extension __QueueDoubleEnded where S: ~Copyable {

    @inlinable
    public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity = .init(clamping: .zero)
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        self.init(store: S(minimumCapacity: minimumCapacity))
    }

    @inlinable
    public init<E: ~Copyable>(capacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity)
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        self.init(store: S(minimumCapacity: capacity))
    }

    @inlinable
    public init<E>(minimumCapacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity = .init(clamping: .zero))
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        self.init(
            store: .init(
                Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring(
                    minimumCapacity: minimumCapacity
                )
            )
        )
    }

    @inlinable
    public init<E: ~Copyable>(minimumCapacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity = .init(clamping: .zero))
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        self.init(
            store: .init(
                Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring(
                    minimumCapacity: minimumCapacity
                )
            )
        )
    }

    @inlinable
    public init<E>(capacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared
    {
        self.init(
            store: .init(
                Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded(
                    minimumCapacity: capacity
                )
            )
        )
    }

    @inlinable
    public init<E: ~Copyable>(capacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared
    {
        self.init(
            store: .init(
                Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded(
                    minimumCapacity: capacity
                )
            )
        )
    }
}

extension __QueueDoubleEnded where S: ~Copyable {

    @inlinable
    public mutating func push<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        _ element: consuming E,
        to position: Buffer.Position
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        store.push(element, to: position)
    }

    @inlinable
    public mutating func push<E: ~Copyable>(_ element: consuming E, to position: Buffer.Position)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        store.modify(consuming: element) { ring, element in
            ring.push(element, to: position)
        }
    }

    @inlinable
    public mutating func push<E: ~Copyable>(
        _ element: consuming E,
        to position: Buffer.Position
    ) -> E?
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        store.push(element, to: position)
    }

    @inlinable
    public mutating func push<E: ~Copyable>(
        _ element: consuming E,
        to position: Buffer.Position
    ) -> E?
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared
    {
        store.modify(consuming: element) { ring, element -> E? in
            ring.push(element, to: position)
        }
    }
}

extension __QueueDoubleEnded where S: ~Copyable {

    @inlinable
    public mutating func insert<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        _ element: consuming E,
        at index: Index::Index<E>
    ) -> E?
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        store.insert(element, at: index)
    }

    @inlinable
    public mutating func insert<E: ~Copyable>(
        _ element: consuming E,
        at index: Index::Index<E>
    ) -> E?
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        store.modify(consuming: element) { ring, element -> E? in
            ring.insert(element, at: index)
        }
    }

    @inlinable
    public mutating func insert<E: ~Copyable>(
        _ element: consuming E,
        at index: Index::Index<E>
    ) -> E?
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        store.insert(element, at: index)
    }

    @inlinable
    public mutating func insert<E: ~Copyable>(
        _ element: consuming E,
        at index: Index::Index<E>
    ) -> E?
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared
    {
        store.modify(consuming: element) { ring, element -> E? in
            ring.insert(element, at: index)
        }
    }
}

extension __QueueDoubleEnded where S: ~Copyable {

    @inlinable
    public mutating func remove<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        at index: Index::Index<E>
    ) -> E?
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        store.remove(at: index)
    }

    @inlinable
    public mutating func remove<E: ~Copyable>(
        at index: Index::Index<E>
    ) -> E?
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        store.modify { ring -> E? in ring.remove(at: index) }
    }

    @inlinable
    public mutating func remove<E: ~Copyable>(
        at index: Index::Index<E>
    ) -> E?
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        store.remove(at: index)
    }

    @inlinable
    public mutating func remove<E: ~Copyable>(
        at index: Index::Index<E>
    ) -> E?
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared
    {
        store.modify { ring -> E? in ring.remove(at: index) }
    }

    @inlinable
    public mutating func remove<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        range: Swift.Range<Index::Index<E>>
    ) -> Bool
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        store.remove(range: range)
    }

    @inlinable
    public mutating func remove<E: ~Copyable>(
        range: Swift.Range<Index::Index<E>>
    ) -> Bool
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        store.modify { ring in ring.remove(range: range) }
    }

    @inlinable
    public mutating func remove<E: ~Copyable>(
        range: Swift.Range<Index::Index<E>>
    ) -> Bool
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        store.remove(range: range)
    }

    @inlinable
    public mutating func remove<E: ~Copyable>(
        range: Swift.Range<Index::Index<E>>
    ) -> Bool
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared
    {
        store.modify { ring in ring.remove(range: range) }
    }
}

extension __QueueDoubleEnded where S: ~Copyable {

    @inlinable
    public mutating func removeAll<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        capacity: Buffer.Retention = .kept
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        store.removeAll()
        if capacity == .released {
            store = S()
        }
    }

    @inlinable
    public mutating func removeAll<E: ~Copyable>()
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        store.removeAll()
    }

    @inlinable
    public mutating func removeAll<E>(capacity: Buffer.Retention = .kept)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        if capacity == .kept, store.isUnique {
            store.modify { ring in ring.removeAll() }
            return
        }
        let minimum = Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity(
            clamping: capacity == .kept ? store.capacity : .zero
        )
        self.store = .init(
            Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring(
                minimumCapacity: minimum
            )
        )
    }

    @inlinable
    public mutating func removeAll<E>()
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared
    {
        if store.isUnique {
            store.modify { ring in ring.removeAll() }
            return
        }
        self.store = .init(
            Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded(
                minimumCapacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity(clamping: store.capacity)
            )
        )
    }
}

extension __QueueDoubleEnded where S: ~Copyable {

    @inlinable
    public mutating func reserve<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        minimum: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        store.reserve(minimum: minimum)
    }

    @inlinable
    public mutating func reserve<E: ~Copyable>(minimum: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        store.modify { ring in
            ring.reserve(minimum: minimum)
        }
    }
}

extension __QueueDoubleEnded where S: ~Copyable {

    @inlinable
    public func clone<E, Resource: Memory.Growable & ~Copyable>() -> Self
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        Self(store: store.clone())
    }

    @inlinable
    public func clone<E>() -> Self
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        Self(store: store.clone())
    }
}

extension __QueueDoubleEnded: Equatable where S: Equatable {

    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.store == rhs.store
    }
}

extension __QueueDoubleEnded: Hashable where S: Hashable {

    @inlinable
    public func hash(into hasher: inout Hasher) {
        store.hash(into: &hasher)
    }
}

extension __QueueDoubleEnded where S: ~Copyable, S: Store.`Protocol` & Buffer.`Protocol` {

    @inlinable
    public var count: Index::Index<S.Element>.Count { store.count }

    @inlinable
    public var isEmpty: Bool { store.isEmpty }

    @inlinable
    public var capacity: Index::Index<S.Element>.Count { store.capacity }

    @inlinable
    public var freeCapacity: Index::Index<S.Element>.Count {
        store.capacity.subtract.saturating(store.count)
    }
}

extension __QueueDoubleEnded where S: ~Copyable, S: Store.`Protocol` & Buffer.`Protocol` {

    @inlinable
    public subscript(index: Index::Index<S.Element>) -> S.Element {
        _read { yield store[index] }
        _modify { yield &store[index] }
    }

    @inlinable
    public mutating func pop(from position: Buffer.Position) -> S.Element? {
        guard !isEmpty else { return nil }
        switch position {
        case .front:
            return store.move(at: .zero)

        case .back:
            let last: Index::Index<S.Element> = store.count.subtract.saturating(.one).map(Ordinal.init)
            return store.move(at: last)
        }
    }

    @inlinable
    public mutating func take(from position: Buffer.Position) -> S.Element? {
        pop(from: position)
    }

    @inlinable
    public func peek<R>(at position: Buffer.Position, _ body: (borrowing S.Element) -> R) -> R? {
        guard !isEmpty else { return nil }
        switch position {
        case .front:
            return body(store[.zero])

        case .back:
            let last: Index::Index<S.Element> = store.count.subtract.saturating(.one).map(Ordinal.init)
            return body(store[last])
        }
    }

    @inlinable
    public mutating func drain(_ body: (consuming S.Element) -> Void) {
        while !isEmpty {
            body(store.move(at: .zero))
        }
    }

    @inlinable
    public func forEach(_ body: (borrowing S.Element) -> Void) {
        var slot: Index::Index<S.Element> = .zero
        let end = count.map(Ordinal.init)
        while slot < end {
            body(store[slot])
            slot = slot.successor.saturating()
        }
    }
}

extension __QueueDoubleEnded
where
    S: ~Copyable,
    S.Element: Copyable,
    S: Store.`Protocol` & Buffer.`Protocol`
{

    @inlinable
    public func peek(at position: Buffer.Position) -> S.Element? {
        peek(at: position) { copy $0 }
    }
}

extension __QueueDoubleEnded where S: Copyable, S: Store.`Protocol` {

    @inlinable
    public borrowing func clone() -> Self {
        var result = copy self
        result.store.unshare()
        return result
    }
}
