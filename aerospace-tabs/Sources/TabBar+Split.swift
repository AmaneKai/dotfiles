import Foundation

extension TabBar {
    // Split halves follow their on-screen position so h/l match what is visible. Positions are
    // only trusted while the split is focused: AeroSpace parks hidden windows in a corner.
    func alignSplitWithScreen() {
        let members = visibleWindows().filter { $0.layout.hasSuffix(tilesLayoutSuffix) }
        guard members.count > 1, members.contains(where: { $0.id == focused }) else { return }
        let positions = onScreenPositions()
        guard members.allSatisfy({ positions[$0.id] != nil }) else { return }
        let stacked = members[0].layout.hasPrefix(stackedLayoutPrefix)
        let sorted = members.enumerated().sorted { lhs, rhs in
            let lhsPoint = positions[lhs.element.id] ?? .zero
            let rhsPoint = positions[rhs.element.id] ?? .zero
            let lhsValue = stacked ? lhsPoint.y : lhsPoint.x
            let rhsValue = stacked ? rhsPoint.y : rhsPoint.x
            return lhsValue == rhsValue ? lhs.offset < rhs.offset : lhsValue < rhsValue
        }.map(\.element.id)
        let slots = members.compactMap { order.firstIndex(of: $0.id) }.sorted()
        for (slot, id) in zip(slots, sorted) { order[slot] = id }
    }

    // AeroSpace's join-with only pairs tree neighbours and its tree order is hidden, so both
    // windows are first swapped to the front of a flattened tree to make them neighbours.
    func splitWithNextTab(_ command: Command) {
        guard let splitLayout = command.splitLayout else { return }
        reload()
        let tabs = groupIntoTabs(visibleWindows().filter { $0.layout != floatingLayout })
        guard tabs.count > 1 else { return }
        guard let current = tabs.firstIndex(where: { $0.contains(focused) }) else { return }
        let anchorID = focused
        let nextTab = tabs[wrappedIndex(current + 1, count: tabs.count)]
        guard let partnerID = nextTab.entryID(movingBy: 1) else { return }
        let windowCount = tabs.reduce(0) { count, tab in count + tab.members.count }
        aerospace(["flatten-workspace-tree"])
        aerospace(["layout", "--window-id", anchorID, rootLayout])
        moveToTreeFront(partnerID, maxSteps: windowCount)
        moveToTreeFront(anchorID, maxSteps: windowCount)
        aerospace(["join-with", "--window-id", anchorID, "right"])
        aerospace(["layout", "--window-id", anchorID, splitLayout])
        aerospace(["focus", "--window-id", anchorID])
        reload()
    }

    func moveToTreeFront(_ id: String, maxSteps: Int) {
        var steps = 0
        while steps < maxSteps, runAerospace(["swap", "--window-id", id, "dfs-prev"]).succeeded {
            steps += 1
        }
    }
}
