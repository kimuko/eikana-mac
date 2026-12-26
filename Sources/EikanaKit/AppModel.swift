import AppKit
import ServiceManagement

@MainActor
public final class AppModel: ObservableObject {
    @Published public internal(set) var isReady = false
    @Published public internal(set) var isPaused = false
    @Published public internal(set) var hasJapanese = true
    @Published public internal(set) var didRequest = false
    @Published public internal(set) var lastSide: LonePressDetector.Side?
    @Published public internal(set) var opensAtLogin = false
    @Published var sample = ""

    private let monitor = KeyMonitor()
    private var timer: Timer?

    public init() {}

    public func start() {
        monitor.onLonePress = { [weak self] side in
            MainActor.assumeIsolated {
                guard let self, !self.isPaused else { return }
                if InputSourceSwitcher.select(side) { self.lastSide = side }
                else { self.hasJapanese = InputSourceSwitcher.hasJapanese }
            }
        }
        refresh()
        guard !isReady else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.refresh()
                if self.isReady { self.timer?.invalidate(); self.timer = nil }
            }
        }
    }

    public func refresh() {
        let ready = monitor.start() && KeyMonitor.isPermitted
        if ready != isReady { isReady = ready }
        let japanese = InputSourceSwitcher.hasJapanese
        if japanese != hasJapanese { hasJapanese = japanese }
        let login = SMAppService.mainApp.status == .enabled
        if login != opensAtLogin { opensAtLogin = login }
    }

    public func clearSample() { sample = "" }

    public func togglePaused() {
        isPaused.toggle()
        monitor.setPaused(isPaused)
    }

    public func requestPermission() {
        KeyMonitor.requestPermission()
        didRequest = true
        open("x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")
    }

    public func openKeyboardSettings() {
        open("x-apple.systempreferences:com.apple.Keyboard-Settings.extension")
    }

    public func setOpensAtLogin(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            NSAlert(error: error).runModal()
        }
        if SMAppService.mainApp.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
        refresh()
    }

    /// 許可の直後は起動し直さないと反映されないことがある
    public func relaunch() {
        let config = NSWorkspace.OpenConfiguration()
        config.createsNewApplicationInstance = true
        NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: config) { _, error in
            DispatchQueue.main.async { if error == nil { NSApp.terminate(nil) } }
        }
    }

    private func open(_ string: String) {
        if let url = URL(string: string) { NSWorkspace.shared.open(url) }
    }
}
