import Foundation

func printError(_ message: String) {
    FileHandle.standardError.write(Data("aerospace-tabs: \(message)\n".utf8))
}

func wrappedIndex(_ index: Int, count: Int) -> Int {
    ((index % count) + count) % count
}

func fourCharCode(_ text: String) -> OSType {
    text.utf8.reduce(0) { code, byte in (code << 8) | OSType(byte) }
}
