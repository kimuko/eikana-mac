<p align="center"><img src="docs/icon.png" width="128" alt="英かなのアイコン"></p>
<h1 align="center">英かな</h1>
<p align="center">左の⌘で英数、右の⌘でかな。それだけのmacOSアプリです。</p>
<p align="center"><img src="docs/welcome.png" width="400" alt="英かなの画面"></p>

*A tiny macOS menu bar app: tap the left ⌘ for English, the right ⌘ for Japanese.*

## 使いはじめる

### 1. ダウンロードする

**[英かなをダウンロード（zip）](https://github.com/kimuko/eikana-mac/releases/download/v1.0.0/eikana-mac-1.0.0.zip)**

### 2. アプリケーションフォルダに入れる

zipをダブルクリックして開き、出てきた「英かな」を「アプリケーション」フォルダに移します。

### 3. 開く

最初の1回だけ、macOSの警告が出ます（[理由](#app-storeで配っていない理由)）。

1. 「英かな」をダブルクリックします。警告が出たら、「ゴミ箱に入れる」は押さずに閉じます
2. 「システム設定」→「プライバシーとセキュリティ」を開きます
3. 下のほうにある「英かな」の「このまま開く」を押します。確認が出たら、画面に沿って進めます

### 4. 入力監視を許可する

1. 英かなの画面で「システム設定を開く」を押します
2. 「入力監視」の一覧で「英かな」をオンにします
3. 英かなの画面が「準備ができました」に変わったら完了です。変わらないときは「英かなを開き直す」を押します

## 必要なもの

- Apple SiliconのMac
- macOS 14以降（動作を確認したのはmacOS 27.3.1と標準の日本語入力だけです。Google 日本語入力やATOKでは試していません）
- 入力ソースに日本語が追加されていること

## できること

- 左⌘だけを押して離すと英数、右⌘だけならかなに切り替わります
- ⌘Cなどのショートカットでは切り替わりません
- メニューバーから、一時停止やログイン時の自動起動を設定できます

## 更新するとき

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

## App Storeで配っていない理由

**App Storeの決まりの中では、英かながうまく動かないためです。** App Storeのアプリは、「サンドボックス」という制限の中で動かす必要があります。その中で試すと、メニューバーの表示は変わっても、実際の入力は切り替わりませんでした（macOS 27.3.1で確認）。

**最初に警告が出るのは、Appleの「公証」を受けていないためです。** 公証は、App Storeの外で配るアプリをAppleが自動で検査するしくみで、有料の開発者登録が必要です。英かなはまだ受けていません。気になる方は、公開しているソースを確認し、[自分で組み立てて](#ソースから組み立てる)使えます。

## 開発

### ソースから組み立てる

Swift 6以降が必要です。入っていなければ、`xcode-select --install`でコマンドラインツールを入れてください。Xcodeは不要です。

```sh
git clone https://github.com/kimuko/eikana-mac.git
cd eikana-mac
./scripts/build.sh
cp -R dist/英かな.app /Applications/
open /Applications/英かな.app
```

### テストと署名

```sh
swift test
```

`EIKANA_RENDER_DIR`にフォルダを指定してテストを実行すると、アイコンと画面の画像を書き出します。

配布用に署名するときは、`SIGN_ID="Developer ID Application: …" ./scripts/build.sh`のように指定します。公証は別に必要です。

## ⌘英かなとの関係

[⌘英かな](https://github.com/iMasanari/cmd-eikana)の使い心地に影響を受けて、一から書いたアプリです。⌘英かなの作者とは関係がなく、公式の後継でもありません。

## ライセンス

[MIT](LICENSE)
