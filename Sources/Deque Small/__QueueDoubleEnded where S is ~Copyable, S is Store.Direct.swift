public import Buffer
public import Buffer_Ring
public import Deque
public import Memory
public import Memory_Small
public import Storage
public import Store

extension __QueueDoubleEnded where S: ~Copyable, S: Store.Direct {

    public typealias Small<let n: Int> =
        __QueueDoubleEnded<
            Buffer<Storage<Memory.Allocator<Memory.Small<n>>>.Contiguous<S.Element>>.Ring
        >
}
