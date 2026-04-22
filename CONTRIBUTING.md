# Contributing Guide

## 方針

- 小さな差分で早期 Draft PR を歓迎します。
- セキュリティ上の懸念（秘密情報露出等）は Issue ではなく運用担当へ直接連絡してください（Slack: #prj-ai-driven-support）。

## Issue

- 種別ラベル: `security` / `docs` / `tooling` / `feature` / `fix` / `chore`
- 再現手順・期待結果・現状結果を簡潔に記載してください。

## ブランチ運用

- `main`: 安定版。直接 push 禁止。
- `feature/<topic>`: 機能追加/改善。
- `fix/<topic>`: バグ修正。

## コミット規約（推奨）

```text
<type>(scope?): <subject>
```

Types: `feat` `fix` `docs` `chore` `refactor` `perf` `test` `ci` `build` `security`

例:

```text
feat(security): add deny rule for destructive docker commands
```

## PR 要件チェック

- テンプレート全項目を埋める
- 破壊的変更は MIGRATION/移行手順を記載
- 追加/更新したコマンド例は動作確認済みであること

## テスト/検証

- 追加したサンプル/設定は最低限 README 手順で再現可能か確認
- セキュリティスクリプトは失敗パスと成功パス両方をローカルで検証

## ドキュメント

- 構成図やファイル名を変更した場合、他 README の参照箇所も更新

## リリース/CHANGELOG（将来）

- `BREAKING` を含む場合は次バージョンタグ付与（例: `v1.1.0`）

## ライセンス同意 / 取扱い

- 現状「Internal Use Only」扱い。提出されたコントリビューションは社内専用資産として取り扱われます。
- 外部公開へ移行する際は、全コントリビュータの明示/黙示許諾状況を確認し、公開ライセンスへ再同意プロセスを踏む可能性があります。
