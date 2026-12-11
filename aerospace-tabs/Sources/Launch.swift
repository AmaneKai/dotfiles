import Foundation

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
