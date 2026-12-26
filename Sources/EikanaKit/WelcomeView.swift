import SwiftUI

public struct WelcomeView: View {
    @ObservedObject var model: AppModel

    public init(model: AppModel) { self.model = model }

    public var body: some View {
        VStack(spacing: 28) {
            HStack(spacing: 14) {
                key("英数", caption: "左 ⌘", filled: false, active: model.lastSide == .eisu)
                key("かな", caption: "右 ⌘", filled: true, active: model.lastSide == .kana)
            }
            if !model.isReady { permission }
            else if !model.hasJapanese { missingJapanese }
            else { ready }
        }
        .padding(.horizontal, 36)
        .padding(.top, 20)
        .padding(.bottom, 32)
        .frame(width: 400)
    }

    private var permission: some View {
        VStack(spacing: 18) {
            message("入力監視を許可してください",
                    "左右の⌘が押されたことを知るために使います。\n入力した文字は、読み取りも保存もしません。")
            Button("システム設定を開く") { model.requestPermission() }
                .buttonStyle(.borderedProminent).controlSize(.large)
            if model.didRequest {
                VStack(spacing: 6) {
                    Text("「英かな」をオンにしても変わらないときは").font(.callout).foregroundStyle(.secondary)
                    Button("英かなを開き直す") { model.relaunch() }.buttonStyle(.link)
                }
            }
        }
    }

    private var missingJapanese: some View {
        VStack(spacing: 18) {
            message("日本語入力が見つかりません", "キーボード設定の「入力ソース」で、\n日本語を追加してください。")
            Button("キーボード設定を開く") { model.openKeyboardSettings() }
                .buttonStyle(.borderedProminent).controlSize(.large)
        }
    }

    private var ready: some View {
        VStack(spacing: 18) {
            message("準備ができました", "⌘だけを押して離すと切り替わります。")
            TextField("ここで試せます", text: $model.sample).textFieldStyle(.roundedBorder).controlSize(.large)
            Toggle("ログイン時に開く", isOn: Binding(get: { model.opensAtLogin }, set: { model.setOpensAtLogin($0) }))
        }
    }

    private func message(_ title: String, _ body: String) -> some View {
        VStack(spacing: 8) {
            Text(title).font(.title3.weight(.semibold))
            Text(body).foregroundStyle(.secondary).multilineTextAlignment(.center).lineSpacing(3)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func key(_ label: String, caption: String, filled: Bool, active: Bool) -> some View {
        VStack(spacing: 10) {
            Text(label)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(filled ? Color(nsColor: .windowBackgroundColor) : .primary)
                .frame(width: 84, height: 84)
                .background {
                    let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)
                    if filled { shape.fill(.primary) } else { shape.strokeBorder(.primary, lineWidth: 2) }
                }
                .scaleEffect(active ? 1.05 : 1)
                .animation(.spring(duration: 0.25), value: active)
            Text(caption).font(.callout).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}
