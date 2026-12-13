#if Stealing
    public import Deque
    public import Store

    extension __QueueDoubleEnded where S: ~Copyable, S: Store.Direct, S.Element: BitwiseCopyable {

        public typealias Stealing = __QueueDoubleEndedStealing<S.Element>
    }
#endif
