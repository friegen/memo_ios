---
paths:
  - "IrodoriNotesTests/**"
  - "IrodoriNotesUITests/**"
  - "IrodoriNotes/App/UITestSupport.swift"
---
# テスト

- UseCase / Repository / 文字数の数え方 / HTML の変換などのロジックは単体テスト（Swift Testing。Android の src/test にあたる）を書く。DB はメモリ上の GRDB で試す。画面の流れは UI テスト（XCTest。Android の androidTest にあたる）で確かめる
- 単体テストは `IrodoriNotesTests/testutil/TestHelpers.swift` の `makeTestContainer()`（メモリ上の DB・別の保存先の UserDefaults・固定の時計）を使う。ViewModel の非同期の変化は `waitUntil { ... }` で待つ
- UI テストは起動の引数 `-ui-testing`（メモリ上の DB）と `-ui-test-seed <名前>`（ダミーデータ。`App/UITestSupport.swift`）を使う。シミュレーターに入っているデータには触れない
- 起動の引数で状態を決める:
  - レビューのお願い・広告の段階: `-ui-test-launch-count 9`（次に開くと10回目）、`-ui-test-review-stage DISLIKED`、`-ui-test-liked-at 10`
  - ロックの認証の結果: `-ui-test-auth success / cancel / unavailable`
  - 広告（Debug だけ）: `-ui-test-enable-ads`、`-ump-debug-geography EEA -ump-reset`
  - 設定と同じ名前（`-app_launch_count` など）で引数を渡すと、その起動の間はずっと引数の値が優先され、保存しても変わらない（iOS の UserDefaults の決まり）。手で確かめるときの `-review_stage DISLIKED`（段階を固定したいだけ）には使ってよい
- シミュレーター（このプロジェクト専用。**ほかのシミュレーターは使わない・触らない**）:
  - `IrodoriNotes-iPhone17`（iPhone 17 / iOS 27.2）: ふだんのテスト
  - `IrodoriNotes-iOS26`（iPhone 17 / iOS 26.0）: 一番古い iOS。この Xcode では iOS 18 のシミュレーターをダウンロードできない。iOS 18 で使えない書き方はコンパイラが `#available` を求めるので従う
  - `IrodoriNotes-ProMax`（iPhone 17 Pro Max / iOS 27.2）: App Store のスクリーンショット専用（`docs/store/app-store/README.md`）
  - `IrodoriNotes-iPad`（iPad Air 11-inch (M4) / iOS 27.2）: 審査と同じく iPad で iPhone 版が動くときの確認用（起動時の ATT など）
- ユーザーは実機を持っていない。確認はすべてシミュレーターで行い、実機・Face ID・広告・見た目など、こちらで確かめられないところは手順を添えてユーザーに頼む（`docs/steps.md`「実機がないことによる制限」）
