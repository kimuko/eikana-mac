import Carbon

enum InputSourceSwitcher {
    private static let japanese = "com.apple.inputmethod.Japanese"
    private static let roman = "com.apple.inputmethod.Roman"

    static var hasJapanese: Bool { source(mode: japanese) != nil }

    @discardableResult
    static func select(_ side: LonePressDetector.Side) -> Bool {
        let source: TISInputSource? = switch side {
        case .kana: source(mode: japanese)
        case .eisu: source(mode: roman) ?? TISCopyCurrentASCIICapableKeyboardInputSource()?.takeRetainedValue()
        }
        guard let source else { return false }
        return TISSelectInputSource(source) == noErr
    }

    private static func source(mode: String) -> TISInputSource? {
        let list = TISCreateInputSourceList(nil, false)?.takeRetainedValue() as? [TISInputSource] ?? []
        return list.first {
            guard let p = TISGetInputSourceProperty($0, kTISPropertyInputModeID) else { return false }
            return Unmanaged<CFString>.fromOpaque(p).takeUnretainedValue() as String == mode
        }
    }
}
