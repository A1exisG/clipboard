import Foundation
import AppKit
import Combine

final class ClipboardStore: ObservableObject {
    @Published private(set) var items: [ClipItem] = []
    @Published var searchText: String = ""
    @Published var selectedIndex: Int = -1
    @Published private(set) var toastMessage: String?

    private let maxItems = 200
    private var suppressNextChange = false
    private var toastWorkItem: DispatchWorkItem?

    var pinnedItems: [ClipItem] {
        filtered.filter { $0.pinned }
    }

    var recentItems: [ClipItem] {
        filtered.filter { !$0.pinned }
    }

    var combinedItems: [ClipItem] {
        pinnedItems + recentItems
    }

    var selectedItem: ClipItem? {
        guard selectedIndex >= 0, selectedIndex < combinedItems.count else { return nil }
        return combinedItems[selectedIndex]
    }

    private var filtered: [ClipItem] {
        guard !searchText.isEmpty else { return items }
        return items.filter { $0.previewText.localizedCaseInsensitiveContains(searchText) }
    }

    func moveSelection(by delta: Int) {
        let count = combinedItems.count
        guard count > 0 else { return }
        if selectedIndex < 0 {
            selectedIndex = delta > 0 ? 0 : count - 1
        } else {
            selectedIndex = min(max(selectedIndex + delta, 0), count - 1)
        }
    }

    func resetSelection() {
        selectedIndex = -1
    }

    func flashToast(_ text: String) {
        toastMessage = text
        toastWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in self?.toastMessage = nil }
        toastWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2, execute: workItem)
    }

    func add(kind: ClipKind) {
        if case .text(let s) = kind, s.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return
        }
        if let existingIndex = items.firstIndex(where: { $0.kind == kind }) {
            var existing = items.remove(at: existingIndex)
            existing = ClipItem(kind: existing.kind, date: Date(), pinned: existing.pinned)
            items.insert(existing, at: 0)
            return
        }
        items.insert(ClipItem(kind: kind), at: 0)
        trim()
    }

    private func trim() {
        let unpinned = items.filter { !$0.pinned }
        if items.count > maxItems, let last = unpinned.last {
            items.removeAll { $0.id == last.id }
        }
    }

    func togglePin(_ item: ClipItem) {
        guard let index = items.firstIndex(of: item) else { return }
        items[index].pinned.toggle()
    }

    func remove(_ item: ClipItem) {
        items.removeAll { $0.id == item.id }
    }

    func clearAll() {
        items.removeAll { !$0.pinned }
    }

    func willCopyProgrammatically() {
        suppressNextChange = true
    }

    func consumeSuppression() -> Bool {
        if suppressNextChange {
            suppressNextChange = false
            return true
        }
        return false
    }

    func copyToPasteboard(_ item: ClipItem) {
        willCopyProgrammatically()
        let pb = NSPasteboard.general
        pb.clearContents()
        switch item.kind {
        case .text(let s):
            pb.setString(s, forType: .string)
        case .image(let data):
            pb.setData(data, forType: .tiff)
        }
    }
}
