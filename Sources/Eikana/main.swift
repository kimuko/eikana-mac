import AppKit
import Combine
import EikanaKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate, NSWindowDelegate {
    private let model = AppModel()
    private var statusItem: NSStatusItem!
    private var window: NSWindow?
    private var observer: AnyCancellable?

    func applicationDidFinishLaunching(_: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = Artwork.menuBarIcon()
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
        observer = model.$isReady.combineLatest(model.$isPaused).sink { [weak self] ready, paused in
            self?.statusItem.button?.appearsDisabled = !ready || paused
            self?.statusItem.button?.toolTip = !ready ? "英かな: 許可が必要です" : paused ? "英かな: 一時停止中" : "英かな"
        }
        model.start()
        if !model.isReady || !UserDefaults.standard.bool(forKey: "didWelcome") { showWelcome() }
    }

    func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        showWelcome()
        return true
    }

    func windowWillClose(_: Notification) { model.clearSample() }

    func menuNeedsUpdate(_ menu: NSMenu) {
        model.refresh()
        menu.removeAllItems()
        if model.isReady {
            menu.addItem(item(model.isPaused ? "再開" : "一時停止", #selector(togglePause)))
        } else {
            menu.addItem(item("入力監視を許可…", #selector(showWelcome)))
        }
        let login = item("ログイン時に開く", #selector(toggleLogin))
        login.state = model.opensAtLogin ? .on : .off
        menu.addItem(login)
        menu.addItem(.separator())
        menu.addItem(item("使い方", #selector(showWelcome)))
        menu.addItem(item("英かなについて", #selector(showAbout)))
        menu.addItem(.separator())
        menu.addItem(item("終了", #selector(quit)))
    }

    private func item(_ title: String, _ action: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        return item
    }

    @objc private func togglePause() { model.togglePaused() }
    @objc private func toggleLogin() { model.setOpensAtLogin(!model.opensAtLogin) }
    @objc private func quit() { NSApp.terminate(nil) }
    @objc private func showAbout() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(nil)
    }

    @objc private func showWelcome() {
        if window == nil {
            let controller = NSHostingController(rootView: WelcomeView(model: model))
            controller.sizingOptions = .preferredContentSize
            let w = NSWindow(contentViewController: controller)
            w.title = "英かな"
            w.styleMask = [.titled, .closable, .fullSizeContentView]
            w.titlebarAppearsTransparent = true
            w.titleVisibility = .hidden
            w.isReleasedWhenClosed = false
            w.isRestorable = false  // 試し打ちの文字を復元用データに残さない
            w.delegate = self
            w.center()
            window = w
        }
        if model.isReady { UserDefaults.standard.set(true, forKey: "didWelcome") }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}

MainActor.assumeIsolated {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)
    withExtendedLifetime(delegate) { app.run() }
}
