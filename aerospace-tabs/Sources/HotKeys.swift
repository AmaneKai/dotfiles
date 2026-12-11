import Carbon.HIToolbox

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
    HotKey(command: .splitSideBySide, keyCode: kVK_ANSI_B, modifiers: UInt32(optionKey | shiftKey)),
    HotKey(command: .splitStacked, keyCode: kVK_ANSI_V, modifiers: UInt32(optionKey | shiftKey)),
]

let hotKeySignature = fourCharCode("ATAB")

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
