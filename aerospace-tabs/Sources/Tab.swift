import Foundation

func shortName(_ name: String) -> String {
    guard name.count > maxNameLength else { return name }
    return String(name.prefix(maxNameLength - 1)) + "…"
}

struct Tab {
    let members: [Window]

    var ids: [String] { members.map(\.id) }
    var title: String { members.map { shortName($0.app) }.joined(separator: splitTitleSeparator) }
    var isStacked: Bool { members.first?.layout.hasPrefix(stackedLayoutPrefix) ?? false }

    func contains(_ id: String) -> Bool { members.contains { $0.id == id } }

    func sibling(of id: String, offset: Int) -> String? {
        guard let index = members.firstIndex(where: { $0.id == id }) else { return nil }
        let target = index + offset
        guard members.indices.contains(target) else { return nil }
        return members[target].id
    }

    // Entering a split from the left lands on its first half, from the right on its last.
    func entryID(movingBy offset: Int) -> String? {
        offset >= 0 ? members.first?.id : members.last?.id
    }
}

// All tiled windows form one tab: the split command keeps one split per workspace, and
// AeroSpace does not report which container a window belongs to.
func groupIntoTabs(_ windows: [Window]) -> [Tab] {
    let splitMembers = windows.filter { $0.layout.hasSuffix(tilesLayoutSuffix) }
    var tabs: [Tab] = []
    for window in windows {
        guard window.layout.hasSuffix(tilesLayoutSuffix) else {
            tabs.append(Tab(members: [window]))
            continue
        }
        if window.id == splitMembers.first?.id { tabs.append(Tab(members: splitMembers)) }
    }
    return tabs
}

func moveDirection(stacked: Bool, forward: Bool) -> String {
    switch (stacked, forward) {
    case (true, true): "down"
    case (true, false): "up"
    case (false, true): "right"
    case (false, false): "left"
    }
}
