---
paths:
  - "IrodoriNotes/**"
  - "IrodoriNotesTests/**"
---
# アーキテクチャ

```
画面 (SwiftUI View) → ViewModel → UseCase → Repository → GRDB（SQLite）/ UserDefaults
```
- **UseCase / Repository に protocol を作らない**。具象クラスをそのままイニシャライザで渡す（ユーザーが自分で改修しやすくするため）
- UseCase は1クラス1操作。`func callAsFunction(...) async throws -> ...`、監視するものは `AsyncStream` / `AsyncThrowingStream` を返す `func callAsFunction(...)`（Android の Flow を返す invoke にあたる）
- Repository は DB のレコード（`data/db/record`）↔ ドメインモデル（`domain/model`）の変換を担い、画面側にレコードを出さない
- ViewModel は `@Observable` の `final class`
  - 画面状態: `private(set) var uiState: XxxUiState`（`struct`。Android の `StateFlow<XxxUiState>` にあたる）
  - 一回きりのイベント（「元に戻す」の表示など）: ViewModel に `EventChannel<XxxEvent>`（`util/EventChannel.swift`。Android の `Channel` にあたる）を持ち、`func events() -> AsyncStream<XxxEvent>` を View が `.task` で受け取る（AsyncStream をそのまま持つと、画面が隠れて受け取りをやめたときに終わってしまうため）
  - 画面が出ている間の監視は、ViewModel の `func observe() async` を View の `.task` から呼ぶ（Android の repeatOnLifecycle(STARTED) にあたる）
  - ViewModel は `AppContainer.makeXxxViewModel()` で作り、View の `@State` に持つ
- DI はライブラリを使わず、`App/AppContainer.swift` で Repository・UseCase を作って渡す（Android の Koin のモジュールにあたる）
- 設定値は UserDefaults（Android の DataStore にあたる）。DB に入れない
- 日時は epoch millis（`Int64`）で保存し、表示時にフォーマットする（Android と同じ。将来のバックアップの共通化のため）
- **並行処理**: `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`（Approachable Concurrency）なので、何も書かなければメインスレッドで動く。DB の中で使う型（レコード・DAO・ドメインモデル・`CharCounter` など）には `nonisolated` を付けて、別スレッドでも使えるようにする（DB の読み書きは GRDB が別スレッドで行う）
- ログは `AppLog.error("...")`
- フォルダ: `App/`（入り口・AppContainer）、`ads/`、`data/`（db・settings・repository）、`domain/`（model・usecase）、`ui/<画面>/`、`util/`（文字数・HTML の変換など）、`Resources/`（Assets・xcstrings・licenses.json）
