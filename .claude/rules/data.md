---
paths:
  - "IrodoriNotes/data/**"
  - "IrodoriNotes/domain/**"
---
# データ

- **DB（GRDB）**: スキーマを変えたら `DatabaseMigrator` に新しいマイグレーションを足す。今あるマイグレーション（"v1" など）は書き換えない（公開した版・審査中の版のメモが壊れるため）。消して作り直す設定 `eraseDatabaseOnSchemaChange` は使わない（メモが消えるため）
- DAO は `enum XxxDao` の static 関数（`(_ db: Database, ...)` を受け取り、SQL を書く）。Repository は `AppDatabase` を受け取り、`database.writer.write { db in ... }`（トランザクション）の中で DAO を呼ぶ
- **削除**: メモ・フォルダの削除は `deletedAt` を立てるソフトデリート。一覧のクエリでは `deletedAt IS NULL` を必ず条件に入れる
- **一覧で本文を読まない**: メモの一覧は1行目・文字数・日時だけを読む。本文（html / plainText）を読むのは編集画面用の1件取得だけ（Android と同じ。長いメモで一覧が重くならないように）
- **1メモの上限**: `MemoPolicy.maxChars`（100,000 文字）
- **フォルダの階層**: 最大5階層（`FolderPolicy.maxDepth`）。上・中の階層をたどる処理は `data/repository/FolderTree.swift`（全フォルダを読んで Swift でたどる）。中身が変わったら上の階層すべての更新日を進める
