---
paths:
  - "**/*.xcstrings"
  - "tools/strings/**"
  - "IrodoriNotes/ui/**"
---
# 文字列

- **ハードコード禁止**。`Resources/Localizable.xcstrings`（String Catalog）に、**Android の strings.xml と同じ name をキーにして**、対応している**9言語すべて**を入れる: `en`（英語・既定）、`ja`、`es`、`pt`（ブラジルの言い回し）、`fr`、`de`、`ko`、`zh-Hant`（繁体字中国語）、`id`（インドネシア語）
  - 足し忘れは `LocalizationTests` が失敗する。言語によらず同じもの（記号など）はキーを作らない
  - Info.plist の文言（アプリ名・Face ID の説明など）は `Resources/InfoPlist.xcstrings`
- **Android の訳の取り込み**: `python3 tools/strings/import_android_strings.py <name> ...`（9言語を一度に入れる。`%1$s` → `%1$@` などの書き換え・plurals にも対応）。iOS だけの文言は手で9言語を書く
  - Android の `%1$s` / `%1$d` は iOS では `%1$@` / `%1$lld` にする
- 数を含む文言は String Catalog の複数形（plural）。スペイン語・ポルトガル語・フランス語は one / many / other、ドイツ語は one / other、韓国語・中国語・インドネシア語は other だけ（Android と同じ）
- フランス語は ? ! : ; » の前と « の後に改行しない空白（U+00A0）を入れる
- **Swift の文字列として使うとき**: `L10n.string("key")` / `L10n.format("key", 引数...)`。数の入った複数形は `L10n.count("key", 数)`（3桁区切りも付く）。SwiftUI の `Text("key")` は自動で訳される。`Label(条件 ? "a" : "b", ...)` のように三項演算子にすると訳されない文字列になるので `LocalizedStringKey("a")` と書く
