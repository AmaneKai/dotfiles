import AppKit

final class TabBar: NSObject {
    var items: [NSStatusItem] = []
    var shownTargets: [String] = []
    let queue = DispatchQueue(label: "aerospace-tabs")
    // AeroSpace does not expose its tree order, so the tab order is kept here.
    var order: [String] = []
    var lastFocused = ""
    var focused = ""
    var windows: [Window] = []

    func start() {
        let center = DistributedNotificationCenter.default()
        for command in Command.allCases {
            center.addObserver(forName: command.notificationName, object: nil, queue: .main) {
                [weak self] _ in self?.handle(command)
            }
        }
        handle(.refresh)
    }

    func handle(_ command: Command) {
        queue.async {
            switch command {
            case .refresh: self.reload()
            case .splitSideBySide, .splitStacked: self.splitWithNextTab(command)
            default: self.step(command)
            }
            self.render()
        }
    }

    func reload() {
        windows = aerospace(["list-windows", "--all", "--format", windowFormat])
            .split(separator: "\n")
            .compactMap(parseWindow)
        focused = currentFocus()
        syncOrder()
        alignSplitWithScreen()
    }

    func currentFocus() -> String {
        aerospace(["list-windows", "--focused", "--format", "%{window-id}"])
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func syncOrder() {
        let liveIDs = Set(windows.map(\.id))
        order.removeAll { !liveIDs.contains($0) }
        var anchor = lastFocused
        for window in windows where !order.contains(window.id) {
            insert(window.id, after: anchor)
            anchor = window.id
        }
        if !focused.isEmpty { lastFocused = focused }
    }

    func insert(_ id: String, after anchor: String) {
        guard let anchorIndex = order.firstIndex(of: anchor) else {
            order.append(id)
            return
        }
        order.insert(id, at: anchorIndex + 1)
    }

    func visibleWindows() -> [Window] {
        let focusedWorkspace = windows.filter(\.workspaceIsFocused).map { ($0.id, $0) }
        let byID = Dictionary(focusedWorkspace, uniquingKeysWith: { first, _ in first })
        return order.compactMap { byID[$0] }
    }

    func visibleTabs() -> [Tab] {
        groupIntoTabs(visibleWindows())
    }
}
