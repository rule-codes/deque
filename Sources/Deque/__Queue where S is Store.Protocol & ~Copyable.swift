public import Buffer
public import Buffer_Ring
public import Memory
public import Queue
public import Storage
public import Store

extension __Queue where S: Store.`Protocol` & ~Copyable {

    public typealias DoubleEnded =
        __QueueDoubleEnded<
            Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<S.Element>>.Ring
        >
}
