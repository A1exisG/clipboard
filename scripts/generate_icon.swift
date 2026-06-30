import AppKit

let sizes: [Int] = [16, 32, 64, 128, 256, 512, 1024]

let rootDir = FileManager.default.currentDirectoryPath
let iconsetDir = "\(rootDir)/build/AppIcon.iconset"
try? FileManager.default.removeItem(atPath: iconsetDir)
try! FileManager.default.createDirectory(atPath: iconsetDir, withIntermediateDirectories: true)

func drawIcon(size: CGFloat) -> NSImage {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()

    let rect = NSRect(x: 0, y: 0, width: size, height: size)
    let cornerRadius = size * 0.22
    let path = NSBezierPath(roundedRect: rect, xRadius: cornerRadius, yRadius: cornerRadius)

    let gradient = NSGradient(colors: [
        NSColor(calibratedRed: 0.35, green: 0.42, blue: 0.98, alpha: 1.0),
        NSColor(calibratedRed: 0.18, green: 0.62, blue: 0.95, alpha: 1.0)
    ])
    gradient?.draw(in: path, angle: -90)

    let symbolConfig = NSImage.SymbolConfiguration(pointSize: size * 0.52, weight: .semibold)
    if let symbol = NSImage(systemSymbolName: "doc.on.clipboard.fill", accessibilityDescription: nil)?
        .withSymbolConfiguration(symbolConfig) {
        let symbolSize = symbol.size
        let drawRect = NSRect(
            x: (size - symbolSize.width) / 2,
            y: (size - symbolSize.height) / 2,
            width: symbolSize.width,
            height: symbolSize.height
        )
        NSColor.white.set()
        symbol.isTemplate = true
        symbol.draw(in: drawRect, from: .zero, operation: .sourceOver, fraction: 1.0)
        let context = NSGraphicsContext.current?.cgContext
        context?.setFillColor(NSColor.white.cgColor)
        context?.clip(to: drawRect, mask: symbol.cgImage(forProposedRect: nil, context: nil, hints: nil)!)
        context?.fill(drawRect)
    }

    image.unlockFocus()
    return image
}

func savePNG(_ image: NSImage, to path: String, size: CGFloat) {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: Int(size),
        pixelsHigh: Int(size),
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    rep.size = NSSize(width: size, height: size)

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    image.draw(in: NSRect(x: 0, y: 0, width: size, height: size))
    NSGraphicsContext.restoreGraphicsState()

    let data = rep.representation(using: .png, properties: [:])!
    try! data.write(to: URL(fileURLWithPath: path))
}

for size in sizes {
    let image1x = drawIcon(size: CGFloat(size))
    savePNG(image1x, to: "\(iconsetDir)/icon_\(size)x\(size).png", size: CGFloat(size))

    if size <= 512 {
        let image2x = drawIcon(size: CGFloat(size * 2))
        savePNG(image2x, to: "\(iconsetDir)/icon_\(size)x\(size)@2x.png", size: CGFloat(size * 2))
    }
}

print("Iconset généré dans \(iconsetDir)")
