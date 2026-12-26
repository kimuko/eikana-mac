import Testing
@testable import EikanaKit

private let cmd: UInt64 = 0x100000, L: UInt64 = 0x08, R: UInt64 = 0x10
private let shift: UInt64 = 0x20002, caps: UInt64 = 0x10000

private func run(_ inputs: [LonePressDetector.Input]) -> [LonePressDetector.Side] {
    var d = LonePressDetector()
    return inputs.compactMap { d.handle($0) }
}
private func left(_ f: UInt64) -> LonePressDetector.Input { .modifier(keyCode: 55, flags: f) }
private func right(_ f: UInt64) -> LonePressDetector.Input { .modifier(keyCode: 54, flags: f) }
private func shiftKey(_ f: UInt64) -> LonePressDetector.Input { .modifier(keyCode: 56, flags: f) }

@Test func 左だけで英数() { #expect(run([left(cmd | L), left(0)]) == [.eisu]) }
@Test func 右だけでかな() { #expect(run([right(cmd | R), right(0)]) == [.kana]) }
@Test func 続けて押しても毎回反応() { #expect(run([left(cmd | L), left(0), right(cmd | R), right(0), right(cmd | R), right(0)]) == [.eisu, .kana, .kana]) }
@Test func ショートカットでは反応しない() { #expect(run([left(cmd | L), .other, left(0)]) == []) }
@Test func 離したあとの入力は影響しない() { #expect(run([.other, right(cmd | R), right(0), .other]) == [.kana]) }
@Test func Shiftを後から押したら反応しない() { #expect(run([left(cmd | L), shiftKey(cmd | L | shift), shiftKey(cmd | L), left(0)]) == []) }
@Test func Shiftを先に押していたら反応しない() { #expect(run([shiftKey(shift), left(shift | cmd | L), shiftKey(cmd | L), left(0)]) == []) }
@Test func CapsLockがオンでも反応() { #expect(run([left(caps | cmd | L), left(caps)]) == [.eisu]) }
@Test func 左右同時は反応しない() {
    #expect(run([left(cmd | L), right(cmd | L | R), left(cmd | R), right(0)]) == [])
    #expect(run([left(cmd | L), right(cmd | L | R), right(cmd | L), left(0)]) == [])
}
@Test func リセットで取り消し() {
    var d = LonePressDetector()
    _ = d.handle(left(cmd | L)); d.reset()
    #expect(d.handle(left(0)) == nil)
}
