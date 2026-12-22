import AppKit

// Finder uses the image's logical size for layout; include both display scales.
let image = NSImage(size: NSSize(width: 680, height: 420))
for scale in [1, 2] {
    let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: 680 * scale, pixelsHigh: 420 * scale,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
        isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    )!
    bitmap.size = image.size
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    let canvas = NSRect(origin: .zero, size: image.size)
    let ink = NSColor(srgbRed: 0.88, green: 1, blue: 0.94, alpha: 1)
    NSGradient(
        starting: NSColor(srgbRed: 0.025, green: 0.19, blue: 0.15, alpha: 1),
        ending: NSColor(srgbRed: 0.06, green: 0.39, blue: 0.28, alpha: 1)
    )!.draw(in: canvas, angle: 90)

    func line(_ x: CGFloat, _ y: CGFloat, _ endX: CGFloat, _ endY: CGFloat, width: CGFloat = 1) {
        let path = NSBezierPath()
        path.move(to: NSPoint(x: x, y: y))
        path.line(to: NSPoint(x: endX, y: endY))
        path.lineWidth = width
        path.stroke()
    }

    for offset in stride(from: 0, through: 680, by: 16) {
        ink.withAlphaComponent(offset % 80 == 0 ? 0.19 : 0.07).setStroke()
        let x = CGFloat(offset) + 0.5
        line(x, 0, x, canvas.height)
        if x < canvas.height { line(0, x, canvas.width, x) }
    }

    ink.set()
    for inset: CGFloat in [12.5, 17.5] {
        NSBezierPath(rect: canvas.insetBy(dx: inset, dy: inset)).stroke()
    }

    // Finder draws the icons and their dark labels over these guides.
    for x: CGFloat in [180, 500] {
        NSBezierPath(ovalIn: NSRect(x: x - 71, y: 142, width: 142, height: 142)).stroke()
        line(x, 298, x, 323)
        line(x, 102, x, 84)
        ink.withAlphaComponent(0.82).setFill()
        NSBezierPath(roundedRect: NSRect(x: x - 71, y: 117, width: 142, height: 22),
                     xRadius: 5, yRadius: 5).fill()
    }
    line(69, 213, 92, 213)
    line(588, 213, 611, 213)

    func label(_ text: String, x: CGFloat? = nil, y: CGFloat, font: NSFont, spacing: CGFloat = 0) {
        let title = NSAttributedString(string: text, attributes: [
            .font: font, .foregroundColor: ink, .kern: spacing,
        ])
        title.draw(at: NSPoint(x: x ?? canvas.midX - title.size().width / 2, y: y))
    }

    label("WesomeCloud", x: 36, y: 356, font: .systemFont(ofSize: 24, weight: .bold))
    label("MACOS INSTALLER", x: 37, y: 340, font: .monospacedSystemFont(ofSize: 10, weight: .medium), spacing: 2)
    label("DRAG TO INSTALL", y: 225, font: .monospacedSystemFont(ofSize: 13, weight: .semibold), spacing: 1.2)
    ink.setFill()
    NSBezierPath(ovalIn: NSRect(x: 265, y: 207, width: 12, height: 12)).fill()
    line(271, 213, 398, 213, width: 7)
    let tip = NSBezierPath()
    tip.move(to: NSPoint(x: 389, y: 224))
    tip.line(to: NSPoint(x: 413, y: 213))
    tip.line(to: NSPoint(x: 389, y: 202))
    tip.fill()

    line(17.5, 71.5, 662.5, 71.5)
    label("Open WesomeCloud from Applications", y: 44, font: .systemFont(ofSize: 18, weight: .semibold))
    label("Don’t open WesomeCloud from this window.", y: 24, font: .systemFont(ofSize: 14))
    NSGraphicsContext.restoreGraphicsState()
    image.addRepresentation(bitmap)
}
try image.tiffRepresentation!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
