import AppKit
import SwiftUI
import Testing
@testable import EikanaKit

/// EIKANA_RENDER_DIR を指定したときだけ、見た目の確認用に画像を書き出す
@MainActor @Test(.enabled(if: ProcessInfo.processInfo.environment["EIKANA_RENDER_DIR"] != nil))
func 画面を書き出す() throws {
    _ = NSApplication.shared
    let dir = URL(fileURLWithPath: ProcessInfo.processInfo.environment["EIKANA_RENDER_DIR"]!)
    for px in [512, 32] { try #require(Artwork.appIconPNG(pixels: px)).write(to: dir.appending(path: "icon\(px).png")) }
    for (name, appearance) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
        for state in ["permission", "ready"] {
            let model = AppModel()
            model.isReady = state == "ready"; model.didRequest = true
            let view = NSHostingView(rootView: WelcomeView(model: model).background(Color(nsColor: .windowBackgroundColor)))
            let w = NSWindow(contentRect: NSRect(origin: .zero, size: view.fittingSize), styleMask: [.borderless], backing: .buffered, defer: false)
            w.isReleasedWhenClosed = false
            w.appearance = NSAppearance(named: appearance)
            w.contentView = view
            RunLoop.main.run(until: Date().addingTimeInterval(0.2))
            let rep = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
            view.cacheDisplay(in: view.bounds, to: rep)
            try #require(rep.representation(using: .png, properties: [:])).write(to: dir.appending(path: "\(state)-\(name).png"))
        }
    }
    let bar = NSImage(size: NSSize(width: 160, height: 128), flipped: false) { r in
        NSColor.white.setFill(); r.fill(); Artwork.menuBarIcon().draw(in: r); return true
    }
    let tiff = try #require(bar.tiffRepresentation)
    try #require(NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:])).write(to: dir.appending(path: "menubar.png"))
}
