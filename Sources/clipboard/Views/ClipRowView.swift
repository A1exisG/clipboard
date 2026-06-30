import SwiftUI

struct ClipRowView: View {
    let item: ClipItem
    let selected: Bool
    let onCopy: () -> Void
    let onPin: () -> Void
    let onDelete: () -> Void

    @State private var hovering = false

    var body: some View {
        HStack(spacing: 10) {
            icon
            content
            Spacer(minLength: 8)
            if hovering {
                actions
            } else if item.pinned {
                Image(systemName: "pin.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(backgroundColor)
        )
        .contentShape(Rectangle())
        .onTapGesture { onCopy() }
        .onHover { hovering = $0 }
    }

    private var backgroundColor: Color {
        if selected { return Color.accentColor.opacity(0.18) }
        if hovering { return Color.primary.opacity(0.06) }
        return Color.clear
    }

    @ViewBuilder
    private var icon: some View {
        if item.isImage, let nsImage = item.nsImage {
            Image(nsImage: nsImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 28, height: 28)
                .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
        } else if let swatch = item.swatchColor {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(swatch)
                .frame(width: 28, height: 28)
                .overlay(
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .stroke(Color.primary.opacity(0.1), lineWidth: 1)
                )
        } else {
            Image(systemName: item.iconName)
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .frame(width: 28, height: 28)
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(item.previewText)
                .font(.system(size: 12.5))
                .lineLimit(1)
                .truncationMode(.tail)
            Text(item.date, style: .time)
                .font(.system(size: 10))
                .foregroundStyle(.tertiary)
        }
    }

    private var actions: some View {
        HStack(spacing: 6) {
            Button(action: onPin) {
                Image(systemName: item.pinned ? "pin.fill" : "pin")
                    .font(.system(size: 11))
            }
            .buttonStyle(.plain)

            Button(action: onDelete) {
                Image(systemName: "trash")
                    .font(.system(size: 11))
            }
            .buttonStyle(.plain)
        }
        .foregroundStyle(.secondary)
    }
}
