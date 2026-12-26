import AppKit

/// 左右2つのキー。左は輪郭だけ(英数)、右は塗り(かな)。アプリとメニューバーで共通の形。
public enum Artwork {
    public static func menuBarIcon() -> NSImage {
        let image = NSImage(size: NSSize(width: 20, height: 16), flipped: false) { _ in
            NSColor.black.set()
            let left = NSBezierPath(roundedRect: NSRect(x: 1.75, y: 4.25, width: 7, height: 7.5), xRadius: 2, yRadius: 2)
            left.lineWidth = 1.5
            left.stroke()
            NSBezierPath(roundedRect: NSRect(x: 11, y: 3.5, width: 8.5, height: 9), xRadius: 2.75, yRadius: 2.75).fill()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "英かな"
        return image
    }

    /// 1024×1024の座標で描く
    public static func drawAppIcon() {
        let ink = NSColor(srgbRed: 0.10, green: 0.11, blue: 0.13, alpha: 1)
        let body = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 186, yRadius: 186)
        NSGraphicsContext.saveGraphicsState()
        let shadow = NSShadow()
        shadow.shadowColor = NSColor.black.withAlphaComponent(0.22)
        shadow.shadowBlurRadius = 24
        shadow.shadowOffset = NSSize(width: 0, height: -10)
        shadow.set()
        NSColor.white.setFill()
        body.fill()
        NSGraphicsContext.restoreGraphicsState()
        NSGradient(starting: NSColor(white: 1, alpha: 1), ending: NSColor(srgbRed: 0.93, green: 0.935, blue: 0.945, alpha: 1))?.draw(in: body, angle: -90)

        let left = NSRect(x: 212, y: 372, width: 280, height: 280), right = NSRect(x: 532, y: 372, width: 280, height: 280)
        let outline = NSBezierPath(roundedRect: left.insetBy(dx: 8, dy: 8), xRadius: 70, yRadius: 70)
        outline.lineWidth = 16
        ink.setStroke()
        outline.stroke()
        ink.setFill()
        NSBezierPath(roundedRect: right, xRadius: 78, yRadius: 78).fill()
        glyph("A", in: left, font: .systemFont(ofSize: 150, weight: .medium), color: ink)
        glyph("あ", in: right, font: NSFont(name: "HiraginoSans-W5", size: 146) ?? .systemFont(ofSize: 146, weight: .medium), color: .white)
    }

    /// 字の見た目の中心をキーの中心に合わせる
    private static func glyph(_ text: String, in rect: NSRect, font: NSFont, color: NSColor) {
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: color]))
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        context.textPosition = .zero
        let bounds = CTLineGetImageBounds(line, context)
        context.textPosition = CGPoint(x: rect.midX - bounds.midX, y: rect.midY - bounds.midY)
        CTLineDraw(line, context)
    }

    public static func appIconPNG(pixels: Int) -> Data? {
        guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8, samplesPerPixel: 4,
                                         hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
              let context = NSGraphicsContext(bitmapImageRep: rep) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSGraphicsContext.current = context
        context.cgContext.scaleBy(x: CGFloat(pixels) / 1024, y: CGFloat(pixels) / 1024)
        drawAppIcon()
        return rep.representation(using: .png, properties: [:])
    }
}
