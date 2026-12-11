import AppKit
import Carbon.HIToolbox

let aerospacePath = "/opt/homebrew/bin/aerospace"
let notificationPrefix = "dev.dotfiles.aerospace-tabs."
let lockPath = NSHomeDirectory() + "/.cache/aerospace-tabs.lock"
let lockFileMode: mode_t = 0o644
let maxNameLength = 16
let maxItems = 10
let nativeLayoutPrefix = "macos_native"
let accordionLayoutSuffix = "accordion"
let fieldSeparator: Character = "|"

// app-name goes last: it is the only field that can itself contain the separator.
let windowFormat = "%{window-id}|%{window-layout}|%{workspace-is-focused}|%{app-name}"

enum WindowField: Int, CaseIterable {
    case id, layout, workspaceIsFocused, app
}

struct Window {
    let id: String
    let layout: String
    let workspaceIsFocused: Bool
    let app: String
}

enum Command: String, CaseIterable {
    case refresh, next, prev
    case moveNext = "move-next"
    case movePrev = "move-prev"

    var offset: Int {
        switch self {
        case .next, .moveNext: 1
        case .prev, .movePrev: -1
        case .refresh: 0
        }
    }

    var movesWindow: Bool { self == .moveNext || self == .movePrev }

    var notificationName: Notification.Name { Notification.Name(notificationPrefix + rawValue) }
}

struct HotKey {
    let command: Command
    let keyCode: Int
    let modifiers: UInt32
}

let hotKeys = [
    HotKey(command: .prev, keyCode: kVK_ANSI_H, modifiers: UInt32(optionKey)),
    HotKey(command: .next, keyCode: kVK_ANSI_L, modifiers: UInt32(optionKey)),
    HotKey(command: .movePrev, keyCode: kVK_ANSI_H, modifiers: UInt32(optionKey | shiftKey)),
    HotKey(command: .moveNext, keyCode: kVK_ANSI_L, modifiers: UInt32(optionKey | shiftKey)),
]

func fourCharCode(_ text: String) -> OSType {
    text.utf8.reduce(0) { code, byte in (code << 8) | OSType(byte) }
}

let hotKeySignature = fourCharCode("ATAB")

func printError(_ message: String) {
    FileHandle.standardError.write(Data("aerospace-tabs: \(message)\n".utf8))
}

@discardableResult
func aerospace(_ arguments: [String]) -> String {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: aerospacePath)
    process.arguments = arguments
    let pipe = Pipe()
    process.standardOutput = pipe
    process.standardError = FileHandle.nullDevice
    guard (try? process.run()) != nil else { return "" }
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    guard process.terminationStatus == 0 else { return "" }
    return String(decoding: data, as: UTF8.self)
}

func parseWindow(_ line: Substring) -> Window? {
    let fieldCount = WindowField.allCases.count
    let fields = line.split(separator: fieldSeparator, maxSplits: fieldCount - 1,
                            omittingEmptySubsequences: false).map(String.init)
    guard fields.count == fieldCount else { return nil }
    let layout = fields[WindowField.layout.rawValue]
    guard !layout.hasPrefix(nativeLayoutPrefix) else { return nil }
    return Window(id: fields[WindowField.id.rawValue],
                  layout: layout,
                  workspaceIsFocused: fields[WindowField.workspaceIsFocused.rawValue] == "true",
                  app: fields[WindowField.app.rawValue])
}

func shortName(_ name: String) -> String {
    guard name.count > maxNameLength else { return name }
    return String(name.prefix(maxNameLength - 1)) + "…"
}

func wrappedIndex(_ index: Int, count: Int) -> Int {
    ((index % count) + count) % count
}

final class TabBar: NSObject {
    private var items: [NSStatusItem] = []
    private var shownIDs: [String] = []
    private let queue = DispatchQueue(label: "aerospace-tabs")
    // AeroSpace does not expose its tree order, so the tab order is kept here.
    private var order: [String] = []
    private var lastFocused = ""
    private var focused = ""
    private var windows: [Window] = []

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
            if command == .refresh {
                self.reload()
            } else {
                self.step(command)
            }
            self.render()
        }
    }

    private func reload() {
        windows = aerospace(["list-windows", "--all", "--format", windowFormat])
            .split(separator: "\n")
            .compactMap(parseWindow)
        focused = currentFocus()
        syncOrder()
    }

    private func currentFocus() -> String {
        aerospace(["list-windows", "--focused", "--format", "%{window-id}"])
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func syncOrder() {
        let liveIDs = Set(windows.map(\.id))
        order.removeAll { !liveIDs.contains($0) }
        var anchor = lastFocused
        for window in windows where !order.contains(window.id) {
            insert(window.id, after: anchor)
            anchor = window.id
        }
        if !focused.isEmpty { lastFocused = focused }
    }

    private func insert(_ id: String, after anchor: String) {
        guard let anchorIndex = order.firstIndex(of: anchor) else {
            order.append(id)
            return
        }
        order.insert(id, at: anchorIndex + 1)
    }

    private func visibleWindows() -> [Window] {
        let focusedWorkspace = windows.filter(\.workspaceIsFocused).map { ($0.id, $0) }
        let byID = Dictionary(focusedWorkspace, uniquingKeysWith: { first, _ in first })
        return order.compactMap { byID[$0] }
    }

    private func step(_ command: Command) {
        focused = currentFocus()
        if !visibleWindows().contains(where: { $0.id == focused }) { reload() }
        let tabs = visibleWindows()
        guard tabs.count > 1 else { return }
        guard let current = tabs.firstIndex(where: { $0.id == focused }) else { return }
        guard tabs[current].layout.hasSuffix(accordionLayoutSuffix) else {
            stepSpatially(command)
            return
        }
        let target = tabs[wrappedIndex(current + command.offset, count: tabs.count)].id
        guard !command.movesWindow else {
            swapInOrder(focused, target)
            return
        }
        aerospace(["focus", "--window-id", target])
        focused = target
        lastFocused = target
    }

    private func stepSpatially(_ command: Command) {
        let direction = command.offset > 0 ? "right" : "left"
        if command.movesWindow {
            aerospace(["move", direction])
        } else {
            aerospace(["focus", "--boundaries-action", "wrap-around-the-workspace", direction])
        }
        reload()
    }

    private func swapInOrder(_ firstID: String, _ secondID: String) {
        guard let firstIndex = order.firstIndex(of: firstID),
              let secondIndex = order.firstIndex(of: secondID) else { return }
        order.swapAt(firstIndex, secondIndex)
    }

    private func render() {
        let tabs = visibleWindows()
        let focusedID = focused
        DispatchQueue.main.async { self.draw(tabs, focusedID) }
    }

    private func makeItem() -> NSStatusItem {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.target = self
        item.button?.action = #selector(clicked(_:))
        return item
    }

    // macOS places each new status item to the left of the existing ones, so new items go in
    // at the front and the leftmost ones are removed first. Hidden spare items would still
    // reserve spacing in the menu bar.
    private func resize(to count: Int) {
        while items.count < count { items.insert(makeItem(), at: 0) }
        while items.count > count { NSStatusBar.system.removeStatusItem(items.removeFirst()) }
    }

    private func draw(_ tabs: [Window], _ focusedID: String) {
        let shown = Array(tabs.prefix(maxItems))
        shownIDs = shown.map(\.id)
        resize(to: shown.count)
        for (index, (item, tab)) in zip(items, shown).enumerated() {
            guard let button = item.button else { continue }
            button.tag = index
            button.title = shortName(tab.app)
            button.highlight(tab.id == focusedID)
        }
    }

    @objc private func clicked(_ sender: NSStatusBarButton) {
        guard shownIDs.indices.contains(sender.tag) else { return }
        let id = shownIDs[sender.tag]
        queue.async {
            aerospace(["focus", "--window-id", id])
            self.reload()
            self.render()
        }
    }
}

var tabBar: TabBar?

func handleHotKey(_ event: EventRef?) -> OSStatus {
    var hotKeyID = EventHotKeyID()
    let status = GetEventParameter(event, EventParamName(kEventParamDirectObject),
                                   EventParamType(typeEventHotKeyID), nil,
                                   MemoryLayout<EventHotKeyID>.size, nil, &hotKeyID)
    guard status == noErr else { return status }
    let index = Int(hotKeyID.id)
    guard hotKeys.indices.contains(index) else { return OSStatus(eventNotHandledErr) }
    tabBar?.handle(hotKeys[index].command)
    return noErr
}

func registerHotKeys() {
    var pressed = EventTypeSpec(eventClass: OSType(kEventClassKeyboard),
                                eventKind: UInt32(kEventHotKeyPressed))
    let handlerStatus = InstallEventHandler(GetApplicationEventTarget(),
                                            { _, event, _ in handleHotKey(event) },
                                            1, &pressed, nil, nil)
    guard handlerStatus == noErr else {
        printError("cannot install hotkey handler (\(handlerStatus))")
        return
    }
    for (index, hotKey) in hotKeys.enumerated() {
        var reference: EventHotKeyRef?
        let id = EventHotKeyID(signature: hotKeySignature, id: UInt32(index))
        let status = RegisterEventHotKey(UInt32(hotKey.keyCode), hotKey.modifiers, id,
                                         GetApplicationEventTarget(), 0, &reference)
        if status != noErr { printError("hotkey \(hotKey.command.rawValue) taken (\(status))") }
    }
}

func acquireLock() -> Bool {
    let directory = (lockPath as NSString).deletingLastPathComponent
    try? FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true)
    let descriptor = open(lockPath, O_CREAT | O_RDWR, lockFileMode)
    guard descriptor >= 0 else {
        printError("cannot open \(lockPath)")
        return false
    }
    // The descriptor stays open for the life of the process: closing it releases the lock.
    return lockf(descriptor, F_TLOCK, 0) == 0
}

func send(_ argument: String) -> Never {
    guard let command = Command(rawValue: argument) else {
        let usage = Command.allCases.map(\.rawValue).joined(separator: "|")
        printError("usage: aerospace-tabs [\(usage)]")
        exit(1)
    }
    DistributedNotificationCenter.default().postNotificationName(
        command.notificationName, object: nil, userInfo: nil, deliverImmediately: true)
    exit(0)
}

if let argument = CommandLine.arguments.dropFirst().first { send(argument) }
guard acquireLock() else { exit(0) }

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
tabBar = TabBar()
tabBar?.start()
registerHotKeys()
app.run()
