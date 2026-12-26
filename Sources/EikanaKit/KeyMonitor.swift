import CoreGraphics
import Foundation

/// 見るだけ(listen-only)のイベントタップ。必要な許可は「入力監視」だけ。
final class KeyMonitor {
    var onLonePress: ((LonePressDetector.Side) -> Void)?
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    private var detector = LonePressDetector()
    private var paused = false

    static var isPermitted: Bool { CGPreflightListenEventAccess() }
    static func requestPermission() { CGRequestListenEventAccess() }

    var isRunning: Bool { tap.map(CGEvent.tapIsEnabled) ?? false }

    @discardableResult
    func start() -> Bool {
        if tap != nil { return true }
        guard Self.isPermitted else { return false }
        let types: [CGEventType] = [.flagsChanged, .keyDown, .leftMouseDown, .rightMouseDown, .otherMouseDown, .scrollWheel]
        let mask = types.reduce(CGEventMask(0)) { $0 | (1 << $1.rawValue) }
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap, place: .tailAppendEventTap, options: .listenOnly, eventsOfInterest: mask,
            callback: { _, type, event, info in
                Unmanaged<KeyMonitor>.fromOpaque(info!).takeUnretainedValue().receive(type, event)
                return Unmanaged.passUnretained(event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else { return false }
        self.tap = tap
        source = CFMachPortCreateRunLoopSource(nil, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: !paused)
        return true
    }

    func setPaused(_ value: Bool) {
        paused = value
        detector.reset()
        if let tap { CGEvent.tapEnable(tap: tap, enable: !value) }
    }

    private func receive(_ type: CGEventType, _ event: CGEvent) {
        switch type {
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            detector.reset()
            if !paused, let tap { CGEvent.tapEnable(tap: tap, enable: true) }
        case .flagsChanged:
            let input = LonePressDetector.Input.modifier(
                keyCode: event.getIntegerValueField(.keyboardEventKeycode), flags: event.flags.rawValue)
            if let side = detector.handle(input) {
                DispatchQueue.main.async { [weak self] in self?.onLonePress?(side) }
            }
        default:
            _ = detector.handle(.other)
        }
    }

    deinit {
        if let source { CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes) }
        if let tap { CFMachPortInvalidate(tap) }
    }
}
