import AppKit

func acquireSingleInstanceLock() -> Bool {
    let lockDir = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Application Support/Clipboard")
    try? FileManager.default.createDirectory(at: lockDir, withIntermediateDirectories: true)
    let lockPath = lockDir.appendingPathComponent(".lock").path

    let fileDescriptor = open(lockPath, O_CREAT | O_RDWR, 0o644)
    guard fileDescriptor != -1 else { return true }

    let result = flock(fileDescriptor, LOCK_EX | LOCK_NB)
    return result == 0
}

guard acquireSingleInstanceLock() else {
    exit(0)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
