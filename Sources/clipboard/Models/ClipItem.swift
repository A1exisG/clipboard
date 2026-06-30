import Foundation
import AppKit
import SwiftUI

enum ClipKind: Equatable {
    case text(String)
    case image(Data)
}

enum DetectedType {
    case url, email, color, text, image
}

struct ClipItem: Identifiable, Equatable {
    let id: UUID
    let kind: ClipKind
    let date: Date
    var pinned: Bool

    init(kind: ClipKind, date: Date = Date(), pinned: Bool = false) {
        self.id = UUID()
        self.kind = kind
        self.date = date
        self.pinned = pinned
    }

    var previewText: String {
        switch kind {
        case .text(let s):
            return s.trimmingCharacters(in: .whitespacesAndNewlines)
        case .image:
            return "Image"
        }
    }

    var nsImage: NSImage? {
        if case .image(let data) = kind {
            return NSImage(data: data)
        }
        return nil
    }

    var isImage: Bool {
        if case .image = kind { return true }
        return false
    }

    var detectedType: DetectedType {
        guard case .text(let raw) = kind else { return .image }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return .text }

        if trimmed.range(of: #"^#?[0-9A-Fa-f]{6}$"#, options: .regularExpression) != nil {
            return .color
        }

        if let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) {
            let range = NSRange(trimmed.startIndex..., in: trimmed)
            if let match = detector.firstMatch(in: trimmed, range: range), match.range.length == (trimmed as NSString).length {
                if match.url?.scheme == "mailto" {
                    return .email
                }
                return .url
            }
        }

        return .text
    }

    var iconName: String {
        switch detectedType {
        case .url: return "link"
        case .email: return "envelope.fill"
        case .color: return "paintpalette.fill"
        case .text: return "doc.on.clipboard"
        case .image: return "photo"
        }
    }

    var swatchColor: Color? {
        guard detectedType == .color, case .text(let raw) = kind else { return nil }
        var hex = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if hex.hasPrefix("#") { hex.removeFirst() }
        guard let value = UInt32(hex, radix: 16) else { return nil }
        let r = Double((value >> 16) & 0xFF) / 255
        let g = Double((value >> 8) & 0xFF) / 255
        let b = Double(value & 0xFF) / 255
        return Color(red: r, green: g, blue: b)
    }
}
