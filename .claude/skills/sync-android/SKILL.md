---
name: sync-android
description: memo_ios（いろどりメモの iOS 版）に、Android 版（memo_android）の新しい仕様・機能を取り込む手順。Android 版の requirements.md・steps.md・git log の差分を読み、iOS 版に足りない機能を洗い出し、計画をユーザーに見せてから作る。「Android 版に追いついて」「Android の新しい機能を入れて」「Android の仕様が v1.xx になった」「Android 版と合わせて」「何が足りない？」と言われたら使う。
---

# Android 版の仕様を取り込む（memo_ios）

新しい機能は Android 版が先に作り、iOS 版はそれに合わせる。**いきなり作らない**。計画をユーザーに見せて OK をもらってから作る。

## 1. Android 版を最新にする（読むだけ。変更・コミット・push はしない）
- Mac: `git -C /Users/dobashi/_workspace/04_kojin/03_memo_android_ref pull`（ユーザーの作業用コピー `03_memo_android` から clone したもの。元の `03_memo_android` は読むだけ）
- クラウド: `git -C /home/user/memo_android pull`（friegen/memo_android）

## 2. 差分を読む
- iOS 版の `docs/requirements.md` の先頭「対応している Android の仕様: v1.xx まで」を見る
- memo_android の `docs/requirements.md` で、それより新しい版の印（各節の「（v1.xx）」）が付いたところ
- memo_android の `docs/steps.md`（その版のステップ）と `git log`
- 「機能の候補」「5. 将来対応」にあるものは、Android 版でもまだ作っていないので iOS 版でも作らない

## 3. 計画をユーザーに見せる
- 足りない機能の一覧、iOS で変える必要があるところ（iOS の部品・Apple の決まりに合わせるところ。`docs/requirements.md` に 🟡 で書くもの）、作る順番
- 文字列は Android の strings.xml の name と訳をそのまま使う（`python3 tools/strings/import_android_strings.py <name> ...`。`.claude/rules/strings.md`）
- DB の列を足すときは新しいマイグレーションを足す（`.claude/rules/data.md`）

## 4. 作ったら
- iOS 版の `docs/requirements.md` に iOS で違うところを書き、先頭の「対応している Android の仕様」の版を上げる
- `docs/steps.md` に残す
