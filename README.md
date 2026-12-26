<p align="center"><img src="docs/icon.png" width="128" alt="英かなのアイコン"></p>
<h1 align="center">英かな</h1>
<p align="center">左の⌘で英数、右の⌘でかな。それだけのmacOSアプリです。</p>
<p align="center"><img src="docs/welcome.png" width="400" alt="英かなの画面"></p>

*A tiny macOS menu bar app: tap the left ⌘ for English, the right ⌘ for Japanese.*

## できること

- 左⌘だけを押して離すと英数、右⌘だけならかなに切り替わります
- ⌘Cなどのショートカットでは切り替わりません
- メニューバーから、一時停止やログイン時の自動起動を設定できます

## 必要なもの

- Apple SiliconのMac
- macOS 14以降（動作を確認したのはmacOS 27.3.1と標準の日本語入力だけです。Google 日本語入力やATOKでは試していません）
- 入力ソースに日本語が追加されていること

## 入れ方

1. [リリースページ](https://github.com/kimuko/eikana-mac/releases/latest)からzipをダウンロードして開き、「英かな」をアプリケーションフォルダに入れます
2. 英かなを開きます。**Appleの公証を受けていないため、最初は警告が出て開けません**
3. 「システム設定 → プライバシーとセキュリティ」を開き、下のほうにある英かなの「このまま開く」を押します
4. 案内に沿って「入力監視」で英かなをオンにします。変わらないときは「英かなを開き直す」を押してください

警告が気になる方は、ソースを確認して自分で組み立てることもできます。

### ソースから組み立てる

Swift 6以降が必要です。入っていなければ、`xcode-select --install`でコマンドラインツールを入れてください。Xcodeは不要です。

```sh
git clone https://github.com/kimuko/eikana-mac.git
cd eikana-mac
./scripts/build.sh
cp -R dist/英かな.app /Applications/
open /Applications/英かな.app
```

### 更新するとき

新しい版は、macOSには別のアプリに見えるため、許可の取り直しが必要です。英かなを終了し、次を実行してから入れ直してください。

```sh
tccutil reset ListenEvent io.github.kimuko.eikana
rm -rf /Applications/英かな.app
```

## プライバシー

「入力監視」は、すべてのアプリのキー入力を受け取れる強い許可です。英かなでは次のように扱います。

- 調べるのは⌘やShiftなどの修飾キーだけです。文字キーは「何かが押された」としか扱いません（[KeyMonitor.swift](Sources/EikanaKit/KeyMonitor.swift)、[LonePressDetector.swift](Sources/EikanaKit/LonePressDetector.swift)）
- イベントは見るだけで、書き換えたり送ったりしません
- 通信するコードはありません
- 保存するのは、最初の案内を表示したかどうかだけです

アクセシビリティの許可は使いません。

## App Storeにない理由

App Storeのアプリに必須のサンドボックスの中では、入力ソースを切り替えたという知らせが入力中のアプリに届きません（macOS 27.3.1で確認）。メニューバーの表示だけが変わり、実際の入力は変わらないため、サンドボックスなしで作っています。

## 開発

```sh
swift test
```

`EIKANA_RENDER_DIR`にフォルダを指定してテストを実行すると、アイコンと画面の画像を書き出します。

配布用に署名するときは、`SIGN_ID="Developer ID Application: …" ./scripts/build.sh`のように指定します。公証は別に必要です。

## ⌘英かなとの関係

[⌘英かな](https://github.com/iMasanari/cmd-eikana)の使い心地に影響を受けて、一から書いたアプリです。⌘英かなの作者とは関係がなく、公式の後継でもありません。

## ライセンス

[MIT](LICENSE)
