import Foundation

let aerospacePath = "/opt/homebrew/bin/aerospace"
let notificationPrefix = "dev.dotfiles.aerospace-tabs."
let lockPath = NSHomeDirectory() + "/.cache/aerospace-tabs.lock"
let lockFileMode: mode_t = 0o644
let maxNameLength = 16
let maxItems = 10
let nativeLayoutPrefix = "macos_native"
let tilesLayoutSuffix = "tiles"
let stackedLayoutPrefix = "v_"
let splitTitleSeparator = " │ "
let rootLayout = "h_accordion"
let floatingLayout = "floating"
let fieldSeparator: Character = "|"

// app-name goes last: it is the only field that can itself contain the separator.
let windowFormat = "%{window-id}|%{window-layout}|%{workspace-is-focused}|%{app-name}"
