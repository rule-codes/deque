import Affine
public import Buffer
public import Buffer_Ring
public import Buffer_Shared
public import Index
public import Memory
public import Memory_Allocator
public import Memory_Allocator_Protocol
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
        minimumCapacity: Index::Index<E>.Count = .zero
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        self.init(store: S(minimumCapacity: minimumCapacity))
    }

    @inlinable
    public init<E: ~Copyable>(capacity: Index::Index<E>.Count)
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        self.init(store: S(minimumCapacity: capacity))
    }

    @inlinable
    public init<E>(minimumCapacity: Index::Index<E>.Count = .zero)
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
    public init<E: ~Copyable>(minimumCapacity: Index::Index<E>.Count = .zero)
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
    public init<E>(capacity: Index::Index<E>.Count)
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
    public init<E: ~Copyable>(capacity: Index::Index<E>.Count)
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
        to position: Position
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        switch position {
        case .front:
            store.pushFront(element)

        case .back:
            store.pushBack(element)
        }
    }

    @inlinable
    public mutating func push<E: ~Copyable>(_ element: consuming E, to position: Position)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        store.withUnique(consuming: element) { ring, element in
            switch position {
            case .front:
                ring.pushFront(element)

            case .back:
                ring.pushBack(element)
            }
        }
    }

    /// Inserts `element` at `position`, or hands it back when the deque is full.
    ///
    /// - Returns: `nil` when the element was inserted; the refused element
    ///   itself when `count` equals `capacity`, so it is never destroyed.
    @inlinable
    public mutating func push<E: ~Copyable>(
        _ element: consuming E,
        to position: Position
    ) -> E?
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        switch position {
        case .front:
            store.push.front(element)

        case .back:
            store.push.back(element)
        }
    }

    /// Inserts `element` at `position`, or hands it back when the deque is full.
    ///
    /// - Returns: `nil` when the element was inserted; the refused element
    ///   itself when `count` equals `capacity`, so it is never destroyed.
    @inlinable
    public mutating func push<E: ~Copyable>(
        _ element: consuming E,
        to position: Position
    ) -> E?
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared
    {
        store.withUnique(consuming: element) { ring, element -> E? in
            switch position {
            case .front:
                return ring.push.front(element)

            case .back:
                return ring.push.back(element)
            }
        }
    }
}

extension __QueueDoubleEnded where S: ~Copyable {

    @inlinable
    public mutating func removeAll<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        capacity: Retention = .kept
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        store.removeAll()
        if capacity == .released {
            store = S(minimumCapacity: .zero)
        }
    }

    @available(*, deprecated, renamed: "removeAll()")
    @inlinable
    public mutating func clear<E: ~Copyable, Resource: Memory.Growable & ~Copyable>()
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        removeAll()
    }

    @available(*, deprecated, message: "rewrite: removeAll(capacity: $0 ? .kept : .released)")
    @inlinable
    public mutating func clear<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        keepingCapacity: Bool
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        removeAll(capacity: keepingCapacity ? .kept : .released)
    }

    @inlinable
    public mutating func removeAll<E: ~Copyable>()
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        store.remove.all()
    }

    @available(*, deprecated, renamed: "removeAll()")
    @inlinable
    public mutating func clear<E: ~Copyable>()
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        removeAll()
    }

    @inlinable
    public mutating func removeAll<E>(capacity: Retention = .kept)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        let minimum: Index::Index<E>.Count = capacity == .kept ? store.capacity : .zero
        self.store = .init(
            Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring(
                minimumCapacity: minimum
            )
        )
    }

    @available(*, deprecated, renamed: "removeAll()")
    @inlinable
    public mutating func clear<E>()
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        removeAll()
    }

    @available(*, deprecated, message: "rewrite: removeAll(capacity: $0 ? .kept : .released)")
    @inlinable
    public mutating func clear<E>(keepingCapacity: Bool)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        removeAll(capacity: keepingCapacity ? .kept : .released)
    }

    @inlinable
    public mutating func removeAll<E>()
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared
    {
        self.store = .init(
            Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded(
                minimumCapacity: store.capacity
            )
        )
    }

    @available(*, deprecated, renamed: "removeAll()")
    @inlinable
    public mutating func clear<E>()
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared
    {
        removeAll()
    }
}

extension __QueueDoubleEnded where S: ~Copyable {

    @inlinable
    public mutating func reserve<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        minimum: Index::Index<E>.Count
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        store.reserveCapacity(minimum)
    }

    @available(*, deprecated, renamed: "reserve(minimum:)")
    @inlinable
    public mutating func reserve<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        _ minimumCapacity: Index::Index<E>.Count
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        reserve(minimum: minimumCapacity)
    }

    @inlinable
    public mutating func reserve<E: ~Copyable>(minimum: Index::Index<E>.Count)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        store.withUnique { ring in
            ring.reserveCapacity(minimum)
        }
    }

    @available(*, deprecated, renamed: "reserve(minimum:)")
    @inlinable
    public mutating func reserve<E: ~Copyable>(_ minimumCapacity: Index::Index<E>.Count)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        reserve(minimum: minimumCapacity)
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
    public mutating func pop(from position: Position) -> S.Element? {
        guard !isEmpty else { return nil }
        store.unshare()
        switch position {
        case .front:
            return store.move(at: .zero)

        case .back:
            let last: Index::Index<S.Element> = store.count.subtract.saturating(.one).map(Ordinal.init)
            return store.move(at: last)
        }
    }

    @inlinable
    public mutating func take(from position: Position) -> S.Element? {
        pop(from: position)
    }

    @inlinable
    public func peek<R>(at position: Position, _ body: (borrowing S.Element) -> R) -> R? {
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
        store.unshare()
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
    public func peek(at position: Position) -> S.Element? {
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
