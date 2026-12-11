import Foundation

enum WindowField: Int, CaseIterable {
    case id, layout, workspaceIsFocused, app
}

struct Window {
    let id: String
    let layout: String
    let workspaceIsFocused: Bool
    let app: String
}

func runAerospace(_ arguments: [String]) -> (succeeded: Bool, output: String) {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: aerospacePath)
    process.arguments = arguments
    let pipe = Pipe()
    process.standardOutput = pipe
    process.standardError = FileHandle.nullDevice
    guard (try? process.run()) != nil else { return (false, "") }
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    return (process.terminationStatus == 0, String(decoding: data, as: UTF8.self))
}

@discardableResult
func aerospace(_ arguments: [String]) -> String {
    let result = runAerospace(arguments)
    return result.succeeded ? result.output : ""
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
