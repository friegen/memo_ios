---
paths:
  - "IrodoriNotes.xcodeproj/**"
  - "IrodoriNotes/Resources/licenses.json"
---
# Xcode のプロジェクト・パッケージ

- プロジェクトは Xcode 27 の新しい形式（`IrodoriNotes.xcodeproj/project.xcproj`、JSON）。手で直したら `xcrun xcprojformatter --update IrodoriNotes.xcodeproj` で整える
  - テストのターゲットの `product-type` は `bundle.unit-test` / `bundle.ui-testing`
  - スキームは共有スキーム（`xcshareddata/xcschemes/IrodoriNotes.xcscheme`）。ターゲットを足したら `BlueprintIdentifier`（= ターゲットの `id`）も合わせる
- ライブラリは Swift Package Manager で入れる（Android の Gradle の依存にあたる）: GRDB（DB）、Google Mobile Ads・UMP（広告）
  - `project.xcproj` の書き方: プロジェクトの `"packages"` に `{ "kind": "remote", "repository": "<URL>", "version": { "up-to-next-major-version": "<版>" } }`、ターゲットの `"package-product-members"` に `{ "package": "<リポジトリ名>", "product-name": "<製品名>", "build-phase": { "build-phase": "frameworks" } }`
  - 入った版は `IrodoriNotes.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`（コミットする）
- **オープンソースライセンス**: 一覧は手で管理する（`IrodoriNotes/Resources/licenses.json`）。パッケージを足したら必ず追記する（`LicensesTests` が確かめる）
- AdMob の ID（`ADMOB_*[config=Debug]` はテスト用、`[config=Release]` は本物）は `rules/ads.md`
- 署名の設定（`DEVELOPMENT_TEAM`、Release の実機向けだけ手動の署名）とその理由は skill `release`
