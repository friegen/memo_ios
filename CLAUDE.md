# memo_ios

iPhone 向けメモアプリ「いろどりメモ（Irodori Notes）」の iOS 版。Android 版（memo_android、Google Play で公開済み）と同じアプリを iOS で作る。iOS 版は App Store の審査中（未公開）。

## 仕様
- 正は **Android 版の `docs/requirements.md`**。iOS で違うところだけを `docs/requirements.md` に書く
- 仕様にない機能・Android 版にない機能を足さない（「5. 将来対応」「機能の候補」も作らない）。迷ったら両方の requirements.md を見て、決まらなければユーザーに聞く。Android 版の新しい仕様の取り込みは skill `sync-android`
- 課金（広告を消す）は iOS だけの例外で未定。**決まるまで作らない**（調べることは `docs/requirements.md` の「課金」）
- Android 版は**読むだけ**（変更・コミット・push しない）: Mac `/Users/dobashi/_workspace/04_kojin/03_memo_android_ref`、クラウド `/home/user/memo_android`（friegen/memo_android）

## 基本
- Bundle ID `xyz.friegen.memo` / 最低 iOS 18.0 / **iPhone だけ** / Xcode 27.2・Swift 5 モード / SwiftUI / GRDB / SPM
- `画面 → ViewModel → UseCase → Repository → GRDB / UserDefaults`。**UseCase / Repository に protocol を作らない**（ユーザーが改修しやすいように）
- ユーザーは Android のエンジニア。iOS 特有のことは Android の何にあたるかを添えて、やさしい日本語で書く

## 事故を防ぐ決まり
- 開発中・シミュレーターの確認は必ず **Debug**（AdMob はテスト用の ID。本物の広告をタップするとアカウントが止まる）
- **広告を出すかどうかの判断は `AdsAvailability.isEnabled` の1か所だけ**。新しい広告もここを通す
- 起動したときの順番（active を待つ → 同意 → ATT → 広告の初期化）を変えない（`rules/ads.md`）
- DB のスキーマを変えたら新しいマイグレーションを足す。今あるものは書き換えない
- 文字列は9言語すべてに入れる
- シミュレーターは専用の `IrodoriNotes-*` だけ。別のアプリの iOS 版（`/Users/dobashi/_workspace/04_kojin/01_kataomoi_blsy_ios`）のフォルダ・プロジェクト・シミュレーターに触らない
- Xcode の同期フォルダ（`IrodoriNotes/`・`IrodoriNotesTests/`・`IrodoriNotesUITests/`）に .md を置かない（アプリに入る）
- 鍵・証明書・プロファイル・パスワード、ユーザーの個人情報（スクリーンショットの中も）をリポジトリに入れない。参考アプリの名前・アイコン・画像は使わない

## ビルド確認（Mac だけ）
```bash
xcodebuild test -project IrodoriNotes.xcodeproj -scheme IrodoriNotes \
  -destination 'platform=iOS Simulator,name=IrodoriNotes-iPhone17,OS=27.2' -derivedDataPath ./build
```
- ステップの終わりは `name=IrodoriNotes-iOS26,OS=26.0` でも流す。単体テストだけなら `-only-testing:IrodoriNotesTests`

## ブランチ・コミット
- 開発は版ごとのリリースブランチ `release/vX.Y.Z` で行う。main から切り、ストアに出したら main にマージする（main はストアに出ている版）
- push はユーザーが行う。ただし**ブラウザの窓**（claude.ai/code。Xcode がない）ではコミットしたら、その版のリリースブランチ（`release/vX.Y.Z`）に push してよい（main には push しない）。Mac で `git pull` するようユーザーに伝える
- コミットは日本語。PR は頼まれたときだけ。進捗は `docs/steps.md`（`docs/CLAUDE.md`）

## どこに何があるか
| 作業 | 見るところ |
|---|---|
| 層・ViewModel・DI・並行処理 | `.claude/rules/architecture.md` |
| 画面・色・テーマ・ロック・レビュー | `.claude/rules/ui.md` |
| 文字列・訳の取り込み | `.claude/rules/strings.md` |
| DB・削除・フォルダの階層 | `.claude/rules/data.md` |
| 編集欄・本文の HTML・書式・出力 | `.claude/rules/editor.md` |
| 広告・ATT・起動の順番 | `.claude/rules/ads.md` |
| テスト・起動の引数・シミュレーター | `.claude/rules/testing.md` |
| `project.xcproj`・パッケージ・ライセンス | `.claude/rules/xcodeproj.md` |
| リリース前チェック・署名 | skill `release` |
| 仕様・進捗・サイト | `docs/CLAUDE.md` |
| App Store の掲載情報 | `docs/store/CLAUDE.md` |
| アイコン | `tools/icon/README.md` |
