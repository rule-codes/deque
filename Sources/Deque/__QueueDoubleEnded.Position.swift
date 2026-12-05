public import Buffer

extension __QueueDoubleEnded where S: ~Copyable {

    @available(*, deprecated, renamed: "Buffer.Position")
    public typealias Position = __BufferPosition
}
