# Codex CLI ガイド

Codex CLI は、ターミナルで動作するエージェント型のコーディングアシスタントです。本テンプレートのガードレール（`.claude/settings.json`）と文脈（`CLAUDE.md`/`AGENTS.md`）を前提に、安全かつ効率的な変更を支援します。

## クイックスタート
- リポジトリを開く → 目的を伝える → 計画（`update_plan`）→ 実装（`apply_patch`）→ 確認（必要なら実行/読取）。
- 重要: 変更前にローカルチェックを実行
```bash
bash .claude/scripts/deny-check.sh
```

## 代表的な操作
- ファイル読取（出力は短く分割）:
```bash
rg --files -n --hidden -g '!**/.git/**'
sed -n '1,200p' README.md
```
- 変更適用（最小差分のパッチ）:
```text
*** Begin Patch
*** Update File: path/to/file
@@
-旧行
+新行
*** End Patch
```
- 計画の更新（例）: 「スキャン → 実装 → 検証」の3段階で管理。
- 方針: 小さく早く反復。無関係な修正や一括整形は避ける。

## 権限とサンドボックス
- 既定例: workspace-write / network restricted / approvals on-request。
- エスカレーションが必要なケース:
  - ネットワークアクセス（`npm install` 等）
  - ワークスペース外の読み書き
  - 破壊的操作（`rm -rf` など）
- 原則: 破壊的コマンドは提案のみ。ユーザー明示許可なしで実行しない。

## ベストプラクティス
- `.claude/settings.json` のポリシー遵守。疑義は PR で調整。
- ドキュメントは相対リンクで接続（例: `docs/claude-code/README.md`）。
- 出力は要点を短く。大きな変更は事前に「これからやること」を宣言。
- 変更は最小・局所的に。テンプレ共通部とプロジェクト固有部を分ける。
- 検証は変更範囲から（関連ファイルのみ読取→広げる）。

## トラブルシュート
- 出力が途切れる: 読取は 250 行以内で分割（`sed -n '1,250p'`）。
- パッチ適用に失敗: 文脈行が一致していない可能性。対象スニペットを増やすか、`Delete + Add` で置換。
- CI/PR の指摘: `.github/pull_request_template.md` に沿って追記。セキュリティ/リンク切れを重点確認。

参考: 本テンプレートの運用全体は `README.md` と `AGENTS.md` を参照してください。
