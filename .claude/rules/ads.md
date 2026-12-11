---
paths:
  - "IrodoriNotes/ads/**"
  - "IrodoriNotes/App/**"
  - "IrodoriNotes/domain/model/AdPolicy.swift"
  - "IrodoriNotesTests/ads/**"
  - "Config/**"
---
# 広告（AdMob・UMP・ATT）

- ビルド構成（Android の flavor にあたる）: `Debug`（開発用。AdMob は**テスト用の ID**）/ `Release`（ストア用。本物の ID）。開発中・シミュレーター・実機の確認では必ず Debug（本物の広告をタップするとアカウントが止まることがある）
- 出し方の値（間隔・回数など）は `domain/model/AdPolicy.swift` だけで変える
- AdMob の ID は `project.xcproj` のビルドの設定 `ADMOB_*[config=Debug]`（テスト用）/ `[config=Release]`（本物）に書き、`Config/Info.plist` 経由で読む（`ads/AdsConfiguration.swift` の `AdUnitIDs`）
- 広告の SDK は単体テスト・UI テストでは動かさない（`AdsAvailability`。広告まわりのロジックは AdPolicy と ViewModel でテストする）
- **広告を出すかどうかの判断は `AdsAvailability.isEnabled` の1か所だけ**（バナー・アプリ起動広告・リワード広告・同意の確認・ATT は、どれもここを通る。false ならリワード広告なしでフォルダを作れる）。新しい広告の場所を足すときも、ここを通す
  - 「広告を消す」課金を入れることになったら、ここに「購入済み」を足す（今は起動のときに決まる値なので、買ったときに変わるようにする）。課金で調べることは `docs/requirements.md` の「課金」
- テスト用の広告を UI テストで見たいとき（Debug だけ）: `-ui-test-enable-ads`。ヨーロッパの同意の画面: `-ump-debug-geography EEA -ump-reset`

## 新しく起動したときの順番（変えないこと）
`AdsManager.handleColdLaunch` → `ads/AdsLaunchFlow.swift`。起動画面と同じ見た目の覆いを出したまま進める。順番は単体テスト `IrodoriNotesTests/ads/AdsLaunchFlowTests.swift` で確かめている。
1. **アプリが active になるまで待つ**（`didBecomeActiveNotification`。もう active ならすぐ進む）
2. 同意の確認（UMP）。同意が必要な地域の人には同意の画面、ATT をまだ聞いていない人には「IDFA の説明」→「続ける」→ UMP が ATT を出す。出す先の画面ができるまで待つ（`TopViewController.waitForCurrent`。最大3秒）
3. UMP の流れで ATT に答え終わっていれば聞かない。まだ `.notDetermined` なら、active を確かめてから ATT を聞く（`AdsConsentManager.requestTrackingIfNeeded` は**実際にダイアログを出して答えが決まったときだけ** true）
4. 戻り値がまだ `.notDetermined` なら（ダイアログを出せなかったとみなす）、覆いを外し、次に active になったときにもう一度だけ聞く
5. ATT の答えが決まるまで（もう一度聞いても決まらないとわかるまで）、**広告の SDK の初期化・広告の読み込みをしない**（`MobileAdsInitializer.isLaunchFlowFinished`。済むまで `initializeIfAllowed()` は false。バナー・アプリ起動広告・リワード広告のどこからも初期化されない。`onForeground` のアプリ起動広告も出さない）
6. SDK の初期化 → 同意の画面・ATT のダイアログを出さなかった回だけ、アプリ起動広告が3秒（`AdPolicy.appOpenColdStartWait`）以内に用意できれば出す

- なぜこの順番か: アプリが active になる前（`.task` から呼ばれる起動の途中）に ATT を聞くと、iOS はダイアログを出さずに `.notDetermined` のまま返す。同じ Mac で作っている別のアプリが、これで App Store の審査（Guideline 2.1「ATT のダイアログが出ない」）にリジェクトされた
- 審査では iPhone だけのアプリも iPad で動かされる。起動の流れを変えたら、Release の設定で iPhone と iPad（`IrodoriNotes-iPad`）のシミュレーターの両方で ATT が出ることを確かめる（手順は skill `release`）
