---
paths:
  - "IrodoriNotes/ui/editor/**"
  - "IrodoriNotes/util/**"
---
# 編集欄・本文・出力

- メモの編集欄だけ UIKit の `UITextView` を `UIViewRepresentable` で包む（Android でいう「Compose に AndroidView で EditText を埋める」）
- **本文の保存形式**: Android と同じ HTML（`<br>` `<b>` `<i>` `<u>` `<font color="red">`）。変換は `util/MemoHtml.swift`（自前。Apple 標準の HTML 読み込みは WebKit を使い、重く空白も変わるため使わない）。色は名前で保存し、表示色はライト／ダークで切り替える
- **書式**: 本文の1文字ずつに意味の印（`.memoBold` `.memoItalic` `.memoUnderline` `.memoColor`。`util/MemoTextFormat.swift`）を付け、保存はこの印だけから作る。見た目（フォント・傾き・下線・色）は `ui/editor/MemoTextAttributes.swift` が印から作る（`applyVisuals`）。書式の付け外しは `util/TextStyler.swift`（印だけを変える）
  - これから入力する文字の書式は UITextView の `typingAttributes`（`MemoEditorController.updateTypingAttributes`）
  - 斜体は文字を傾ける（`.obliqueness`）。入力欄は TextKit 1（`UITextView(usingTextLayoutManager: false)`）でないと傾かない
- **出力**: PDF・画像・テキスト・HTML（`ui/editor/export/`）。ファイルは一時フォルダの `exports/` に作り、共有シートで渡す（`ui/common/SystemScreens.swift`）
