import AppKit

if let argument = CommandLine.arguments.dropFirst().first { send(argument) }
guard acquireLock() else { exit(0) }

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
tabBar = TabBar()
tabBar?.start()
registerHotKeys()
app.run()
