---
name: release
description: memo_ios（いろどりメモの iOS 版）のリリース前チェックと、署名・アーカイブまわりの手順。Release のビルドと警告、AdMob の ID、プライバシーマニフェストと App のプライバシー、iPhone と iPad のシミュレーターで最初の起動に ATT が出るか、署名（手動の署名・証明書とプロファイルの1年ごとの作り直し）を確かめて docs/steps.md に残す。「リリース前チェック」「リリース準備」「App Store に出す前の確認」「アーカイブ」「署名」「証明書」「プロファイルの期限」「ATT が出るか確かめて」と言われたら使う。ふだんの修正では使わない（ユーザーに頼まれたときだけ）。
---

# リリース前チェック・署名（memo_ios）

Xcode が要るので Mac だけで行う。結果（エラー・警告・直したこと）は `docs/steps.md` に残す。
ブランチは版ごとのリリースブランチ `release/vX.Y.Z`。ストアに出したら main にマージする（main はストアに出ている版）。

## 1. Release のビルド
- Release でビルドし、警告を確かめる
- AdMob の ID: Release は本物、Debug はテスト用（`project.xcproj` の `ADMOB_*[config=Release]` / `[config=Debug]`。`.claude/rules/ads.md`）。Release がテスト用のままなら直す。Release のビルドを開発中に動かして広告をタップしない
- 署名しないで実機向けにビルドできるか確かめるとき: `xcodebuild archive ... -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO -archivePath ./build/...`

## 2. プライバシー
- プライバシーマニフェスト（`IrodoriNotes/Resources/PrivacyInfo.xcprivacy`）と App Store Connect の「App のプライバシー」の申告が、実際の動きと合っているか（入れる中身は `docs/store/app-store-connect.md`）

## 3. 最初の起動で ATT が出るか（起動の流れを変えたら必ず）
審査では iPhone だけのアプリも iPad で動かされる（iPhone のアプリが窓で動く）。Release の設定で、iPhone（`IrodoriNotes-iPhone17`）と iPad（`IrodoriNotes-iPad`）のシミュレーターの両方で確かめる。
1. `xcrun simctl uninstall <端末> xyz.friegen.memo`
2. `xcrun simctl privacy <端末> reset all xyz.friegen.memo`
3. 入れ直して初めて起動し、ATT のダイアログが出ることを確かめる（順番は `.claude/rules/ads.md`）

## 4. 署名（Android の署名鍵・keystore にあたる）
- `DEVELOPMENT_TEAM = 3QAHL8722V`（プロジェクト全体の設定。3つのターゲットが引き継ぐ）。Debug・シミュレーター・テストは自動の署名（`CODE_SIGN_STYLE = Automatic`）
- **アプリのターゲットの Release の実機向け（`[config=Release][sdk=iphoneos*]`）だけ手動の署名**: `CODE_SIGN_STYLE = Manual`・`CODE_SIGN_IDENTITY = "Apple Distribution"`・`PROVISIONING_PROFILE_SPECIFIER = "Irodori Notes App Store"`。アーカイブ（ストアに出す版）はこれで署名される
  - 理由: iPhone の実機を1台も登録していないと、自動の署名ではアーカイブが「Your team has no devices from which to generate a provisioning profile」で失敗する。配布用（App Store Connect 用）のプロファイルはデバイスの登録が要らない
- 証明書（Apple Distribution）は片思いチェッカー iOS と共通（ユーザーの Mac のキーチェーン）。プロファイル「Irodori Notes App Store」はユーザーが開発者サイトで作る
- **証明書とプロファイルは1年ごとに作り直す**（名前を同じにすれば設定は変えなくてよい）
- 鍵・証明書・プロファイルはリポジトリに入れない

## 5. ストアの中身
- 掲載情報・スクリーンショットは `docs/store/`（アプリの見た目を変えたらスクリーンショットを撮り直す。手順は `docs/store/app-store/README.md`）
- アーカイブと App Store Connect への提出はユーザーが Xcode で行う
