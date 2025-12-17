import Foundation

/// A simple binary-heap based priority queue.
/// Provide a `sort` closure such that `sort(a, b) == true` means `a` has higher priority than `b`.
struct PriorityQueue<Element> {
    private var heap: [Element] = []
    private let areInIncreasingOrder: (Element, Element) -> Bool

    init(sort areInIncreasingOrder: @escaping (Element, Element) -> Bool) {
        self.areInIncreasingOrder = areInIncreasingOrder
    }

    init(_ elements: [Element], sort areInIncreasingOrder: @escaping (Element, Element) -> Bool) {
        self.areInIncreasingOrder = areInIncreasingOrder
        self.heap = elements
        buildHeap()
    }

    var isEmpty: Bool { heap.isEmpty }
    var count: Int { heap.count }

    mutating func enqueue(_ element: Element) {
        heap.append(element)
        siftUp(from: heap.count - 1)
    }

    mutating func dequeue() -> Element? {
        guard !heap.isEmpty else { return nil }
        if heap.count == 1 { return heap.removeLast() }
        heap.swapAt(0, heap.count - 1)
        let element = heap.removeLast()
        siftDown(from: 0)
        return element
    }

    func peek() -> Element? { heap.first }

    mutating func removeAll(keepingCapacity keep: Bool = false) {
        heap.removeAll(keepingCapacity: keep)
    }

    // MARK: - Heap helpers

    private mutating func buildHeap() {
        guard heap.count > 1 else { return }
        for index in stride(from: (heap.count / 2) - 1, through: 0, by: -1) {
            siftDown(from: index)
        }
    }

    private mutating func siftUp(from index: Int) {
        var child = index
        var parent = (child - 1) / 2
        while child > 0 && areInIncreasingOrder(heap[child], heap[parent]) {
            heap.swapAt(child, parent)
            child = parent
            parent = (child - 1) / 2
        }
    }

    private mutating func siftDown(from index: Int) {
        var parent = index
        while true {
            let left = 2 * parent + 1
            let right = left + 1
            var candidate = parent

            if left < heap.count && areInIncreasingOrder(heap[left], heap[candidate]) {
                candidate = left
            }
            if right < heap.count && areInIncreasingOrder(heap[right], heap[candidate]) {
                candidate = right
            }
            if candidate == parent { return }
            heap.swapAt(parent, candidate)
            parent = candidate
        }
    }
}
