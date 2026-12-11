import Foundation

extension TabBar {
    func step(_ command: Command) {
        focused = currentFocus()
        if !visibleWindows().contains(where: { $0.id == focused }) { reload() }
        let tabs = visibleTabs()
        guard let current = tabs.firstIndex(where: { $0.contains(focused) }) else { return }
        if command.movesWindow {
            move(tabs, from: current, by: command.offset)
        } else {
            focusNeighbour(tabs, from: current, by: command.offset)
        }
    }

    func focusNeighbour(_ tabs: [Tab], from current: Int, by offset: Int) {
        if let sibling = tabs[current].sibling(of: focused, offset: offset) {
            focusWindow(sibling)
            return
        }
        guard tabs.count > 1 else { return }
        let target = tabs[wrappedIndex(current + offset, count: tabs.count)]
        guard let entryID = target.entryID(movingBy: offset) else { return }
        focusWindow(entryID)
    }

    func focusWindow(_ id: String) {
        aerospace(["focus", "--window-id", id])
        focused = id
        lastFocused = id
    }

    func move(_ tabs: [Tab], from current: Int, by offset: Int) {
        let tab = tabs[current]
        if let sibling = tab.sibling(of: focused, offset: offset) {
            aerospace(["move", moveDirection(stacked: tab.isStacked, forward: offset > 0)])
            swapInOrder(focused, sibling)
            return
        }
        let targetIndex = current + offset
        guard tabs.indices.contains(targetIndex) else { return }
        moveInOrder(tab.ids, past: tabs[targetIndex].ids, forward: offset > 0)
    }

    func moveInOrder(_ movingIDs: [String], past targetIDs: [String], forward: Bool) {
        order.removeAll { movingIDs.contains($0) }
        let insertionIndex = forward
            ? order.lastIndex(where: { targetIDs.contains($0) }).map { $0 + 1 }
            : order.firstIndex(where: { targetIDs.contains($0) })
        guard let insertionIndex else {
            order.append(contentsOf: movingIDs)
            return
        }
        order.insert(contentsOf: movingIDs, at: insertionIndex)
    }

    func swapInOrder(_ firstID: String, _ secondID: String) {
        guard let firstIndex = order.firstIndex(of: firstID),
              let secondIndex = order.firstIndex(of: secondID) else { return }
        order.swapAt(firstIndex, secondIndex)
    }
}
