import AppKit
import SwiftUI
import Combine

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private let store = ClipboardStore()
    private let shortcutStore = ShortcutStore()
    private var monitor: ClipboardMonitor!
    private var hotkeyManager: HotkeyManager!
    private var mouseMonitor: Any?
    private var keyMonitor: Any?
    private var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "Clipboard")
            button.action = #selector(statusItemClicked(_:))
            button.target = self
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }

        popover = NSPopover()
        popover.behavior = .transient
        popover.contentSize = NSSize(width: 320, height: 420)
        popover.contentViewController = NSHostingController(
            rootView: MenuBarView(store: store, shortcutStore: shortcutStore, onCopy: { [weak self] item in
                self?.handleCopy(item)
            })
        )

        monitor = ClipboardMonitor(store: store)
        monitor.start()

        hotkeyManager = HotkeyManager { [weak self] in
            self?.showPopover()
        }
        hotkeyManager.register(combo: shortcutStore.combo)

        shortcutStore.$combo
            .dropFirst()
            .sink { [weak self] combo in
                self?.hotkeyManager.register(combo: combo)
            }
            .store(in: &cancellables)
    }

    func applicationWillTerminate(_ notification: Notification) {
        monitor.stop()
        hotkeyManager.unregister()
    }

    @objc private func statusItemClicked(_ sender: Any?) {
        let isRightClick = NSApp.currentEvent?.type == .rightMouseUp
        if isRightClick {
            showContextMenu()
        } else {
            togglePopover()
        }
    }

    private func togglePopover() {
        if popover.isShown {
            closePopover()
        } else {
            showPopover()
        }
    }

    private func showContextMenu() {
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Quitter Clipboard", action: #selector(quitApp), keyEquivalent: "q"))
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }

    private func showPopover() {
        guard let button = statusItem.button else { return }
        store.resetSelection()
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()

        mouseMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            self?.closePopover()
        }

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handleKeyEvent(event)
        }
    }

    private func closePopover() {
        popover.performClose(nil)
        if let mouseMonitor {
            NSEvent.removeMonitor(mouseMonitor)
            self.mouseMonitor = nil
        }
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
            self.keyMonitor = nil
        }
    }

    private func handleKeyEvent(_ event: NSEvent) -> NSEvent? {
        switch event.keyCode {
        case 125: // flèche bas
            store.moveSelection(by: 1)
            return nil
        case 126: // flèche haut
            store.moveSelection(by: -1)
            return nil
        case 36, 76: // entrée / entrée pavé numérique
            if let item = store.selectedItem {
                handleCopy(item)
                return nil
            }
            return event
        case 53: // échap
            closePopover()
            return nil
        default:
            return event
        }
    }

    private func handleCopy(_ item: ClipItem) {
        store.copyToPasteboard(item)
        store.flashToast("Copié !")
    }
}
