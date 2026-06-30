import Foundation
import AppKit

final class ClipboardMonitor {
    private let store: ClipboardStore
    private var timer: Timer?
    private var lastChangeCount: Int

    init(store: ClipboardStore) {
        self.store = store
        self.lastChangeCount = NSPasteboard.general.changeCount
    }

    func start() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.poll()
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func poll() {
        let pb = NSPasteboard.general
        guard pb.changeCount != lastChangeCount else { return }
        lastChangeCount = pb.changeCount

        if store.consumeSuppression() {
            return
        }

        if let string = pb.string(forType: .string) {
            store.add(kind: .text(string))
        } else if let data = pb.data(forType: .tiff) ?? pb.data(forType: .png) {
            store.add(kind: .image(data))
        }
    }
}
