---
paths:
  - "IrodoriNotes/ui/**"
  - "IrodoriNotes/App/**"
  - "IrodoriNotes/Resources/Assets.xcassets/**"
  - "Config/**"
  - "tools/icon/**"
---
# 画面

- **ナビゲーション**: Android の独自ヘッダーはまねず、iOS 標準のナビゲーションバー・TabView・コンテキストメニューを使う（`docs/requirements.md`「画面」）
  - タブの中で開く画面は `ui/main/AppRoute.swift` に足し、`MainView` の `destination` で画面を返す。開くときはタブの `NavigationPath` に `append` する
  - お知らせ（「元に戻す」付きも）は `container.messageCenter.show(...)`（`ui/common/MessageCenter.swift`）で出し、画面は `.undoBanner($messageCenter.item)` で表示する（画面をまたいで出せる）。並び替えは `SortMenu`、メモの行は `MemoRow`
- **色**: `Assets.xcassets` の色（ライト・ダーク両方の値を持つ）を使う。ライト・ダーク両方で見える色にする
- **テーマ**: `ui/common/ThemeModes.swift` の `WindowThemeApplier` でウィンドウに反映する（`.preferredColorScheme` は使わない）
- **Info.plist**（Android の AndroidManifest.xml にあたる）: 基本はビルドの設定（`INFOPLIST_KEY_*`）に書く。そこで書けないもの（起動画面など）だけ `Config/Info.plist` に書く
- **アイコン・起動画面のロゴ**: `tools/icon/`（Android のベクターを SVG に書き直したもの）から作る。手順は `tools/icon/README.md`
- **ロック**: 端末の認証（LocalAuthentication。Face ID / Touch ID → だめならパスコード）。ロックを外している状態はアプリで1つの `LockSession`（`container.lockSession`。アプリから離れたらすべてロックし直す）、認証は `container.deviceAuthenticator`。ロックした中身を表示している間は、アプリの切り替え画面に中身を映さない。画面を隠すだけで暗号化はしない（UI テストでの結果の決め方は `rules/testing.md`）
- **レビューのお願い**: 回数は `domain/model/ReviewPolicy.swift` で変える。Apple の決まりで独自のレビュー依頼ダイアログは出さず、`requestReview` を使う（`docs/requirements.md`）
