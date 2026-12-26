/// 左右の⌘が「単独で」押して離されたかを判定する。
/// キーの種類を見るのは修飾キーだけで、文字キーは「何かが押された」としか扱わない。
public struct LonePressDetector {
    public enum Side: Equatable, Sendable { case eisu, kana }
    public enum Input { case modifier(keyCode: Int64, flags: UInt64), other }

    private static let leftCommand: (code: Int64, bit: UInt64) = (55, 0x08)
    private static let rightCommand: (code: Int64, bit: UInt64) = (54, 0x10)
    private static let command: UInt64 = 0x100000
    /// shift, control, option, fn(Caps Lockは含めない)
    private static let otherModifiers: UInt64 = 0x20000 | 0x40000 | 0x80000 | 0x800000

    private var candidate: Side?

    public init() {}

    public mutating func reset() { candidate = nil }

    public mutating func handle(_ input: Input) -> Side? {
        let previous = candidate
        candidate = nil
        guard case let .modifier(code, flags) = input else { return nil }

        let side: Side, own: UInt64, opposite: UInt64
        switch code {
        case Self.leftCommand.code: (side, own, opposite) = (.eisu, Self.leftCommand.bit, Self.rightCommand.bit)
        case Self.rightCommand.code: (side, own, opposite) = (.kana, Self.rightCommand.bit, Self.leftCommand.bit)
        default: return nil
        }
        guard flags & (Self.otherModifiers | opposite) == 0 else { return nil }

        if flags & own != 0 {
            candidate = side
            return nil
        }
        return previous == side && flags & Self.command == 0 ? side : nil
    }
}
