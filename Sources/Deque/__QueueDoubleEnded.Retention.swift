public import Buffer

extension __QueueDoubleEnded where S: ~Copyable {

    @available(*, deprecated, renamed: "Buffer.Retention")
    public typealias Retention = __BufferRetention
}
