import Buffer
import Buffer_Test_Support
import Deque
import Deque_Small
import Index
import Memory_Small
import Queue
import Storage
import Testing

enum `Deque.Small Tests` {}

extension `Deque.Small Tests` {
    @Suite
    struct `Deque Small Door Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `the door resolves and is FIFO across the inline→heap spill (byte budget)`() {

            var d = Queue<Int>.DoubleEnded.Small<64>(minimumCapacity: .init(clamping: 4))
            let empty = d.isEmpty
            #expect(empty)

            for value in 1...16 {
                d.push(value, to: .back)
            }
            #expect(d.count == Index<Int>.Count(16))

            var seen: [Int] = []
            while let x = d.pop(from: .front) { seen.append(x) }
            #expect(seen == Array(1...16))
        }

        @Test
        func
            `the door supports both ends + the growable family surface (push / pop / reserve / clear / clone)`()
        {
            var d = Queue<Int>.DoubleEnded.Small<64>()
            d.push(1, to: .back)
            d.push(2, to: .back)
            d.push(0, to: .front)

            #expect(d.pop(from: .front) == 0)
            #expect(d.pop(from: .back) == 2)
            #expect(d.count == Index<Int>.Count(1))

            d.reserve(minimum: .init(clamping: 32))
            #expect(d.capacity >= Index<Int>.Count(32))

            var copy = d.clone()
            copy.push(9, to: .back)
            #expect(d.count == Index<Int>.Count(1))
            #expect(copy.count == Index<Int>.Count(2))

            d.removeAll()
            let cleared = d.isEmpty
            #expect(cleared)
        }

        @Test
        func
            `the door is reachable from a MOVE-ONLY element and tears down exactly once (M1 restatement)`()
        {

            let census = Model.Census()
            do {
                var d = Queue<Model.Element.Tracked>.DoubleEnded.Small<64>(minimumCapacity: .init(clamping: 2))
                d.push(Model.Element.Tracked(id: 1, census: census), to: .back)
                d.push(Model.Element.Tracked(id: 2, census: census), to: .back)
                d.push(Model.Element.Tracked(id: 0, census: census), to: .front)
                #expect(d.count == Index<Model.Element.Tracked>.Count(3))

                if let front = d.pop(from: .front) {
                    #expect(front.id == 0)
                } else {
                    Issue.record("expected the front element")
                }
            }

            #expect(census.died.sorted() == [0, 1, 2])
        }
    }
}
