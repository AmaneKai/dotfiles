import AppKit

extension TabBar {
    func render() {
        let tabs = visibleTabs()
        let focusedID = focused
        DispatchQueue.main.async { self.draw(tabs, focusedID) }
    }

    func makeItem() -> NSStatusItem {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.target = self
        item.button?.action = #selector(clicked(_:))
        return item
    }

    // macOS places each new status item to the left of all existing ones, including system
    // indicators such as the microphone dot. Rebuilding the whole set whenever the count
    // changes keeps the tabs contiguous instead of splitting them around older items.
    // Hidden spare items are avoided because they would still reserve menu bar spacing.
    func resize(to count: Int) {
        guard items.count != count else { return }
        items.forEach { NSStatusBar.system.removeStatusItem($0) }
        items = (0..<count).map { _ in makeItem() }.reversed()
    }

    func draw(_ tabs: [Tab], _ focusedID: String) {
        let shown = Array(tabs.prefix(maxItems))
        shownTargets = shown.compactMap { $0.entryID(movingBy: 1) }
        resize(to: shown.count)
        for (index, (item, tab)) in zip(items, shown).enumerated() {
            guard let button = item.button else { continue }
            button.tag = index
            button.title = tab.title
            button.highlight(tab.contains(focusedID))
        }
    }

    @objc func clicked(_ sender: NSStatusBarButton) {
        guard shownTargets.indices.contains(sender.tag) else { return }
        let id = shownTargets[sender.tag]
        queue.async {
            aerospace(["focus", "--window-id", id])
            self.reload()
            self.render()
        }
    }
}
