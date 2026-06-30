import SwiftUI

struct MenuBarView: View {
    @ObservedObject var store: ClipboardStore
    @ObservedObject var shortcutStore: ShortcutStore
    let onCopy: (ClipItem) -> Void

    @State private var showSettings = false

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            searchField
            Divider()
            list
        }
        .frame(width: 320, height: 420)
        .background(.regularMaterial)
        .overlay(alignment: .bottom) {
            if let toast = store.toastMessage {
                toastView(toast)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: store.toastMessage)
    }

    private var header: some View {
        HStack {
            Image(systemName: "doc.on.clipboard.fill")
                .foregroundStyle(.tint)
            Text("Clipboard")
                .font(.system(size: 13, weight: .semibold))
            Spacer()
            Button(action: { store.clearAll() }) {
                Text("Effacer")
                    .font(.system(size: 11))
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)

            Button(action: { showSettings.toggle() }) {
                Image(systemName: "gearshape")
                    .font(.system(size: 12))
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
            .popover(isPresented: $showSettings, arrowEdge: .bottom) {
                SettingsView(shortcutStore: shortcutStore)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
    }

    private var searchField: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            TextField("Rechercher", text: $store.searchText)
                .textFieldStyle(.plain)
                .font(.system(size: 12))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(Color.primary.opacity(0.05))
        )
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
    }

    private var list: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 2) {
                if !store.pinnedItems.isEmpty {
                    sectionLabel("Épinglés")
                    ForEach(store.pinnedItems) { item in
                        row(for: item)
                    }
                    sectionLabel("Récents")
                        .padding(.top, 6)
                }

                if store.recentItems.isEmpty && store.pinnedItems.isEmpty {
                    emptyState
                } else {
                    ForEach(store.recentItems) { item in
                        row(for: item)
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
        }
    }

    private func row(for item: ClipItem) -> some View {
        ClipRowView(
            item: item,
            selected: store.selectedItem?.id == item.id,
            onCopy: { onCopy(item) },
            onPin: { store.togglePin(item) },
            onDelete: { store.remove(item) }
        )
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(.tertiary)
            .padding(.horizontal, 10)
            .padding(.top, 4)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "clipboard")
                .font(.system(size: 28))
                .foregroundStyle(.tertiary)
            Text("Aucun élément copié")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }

    private func toastView(_ text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill")
            Text(text)
        }
        .font(.system(size: 11, weight: .medium))
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.thinMaterial, in: Capsule())
        .padding(.bottom, 10)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
