# Repository Guidelines

## テンプレート告知
- 本文書は GitHub Template 由来です。各プロジェクトで必ず書き換え・追記してください（初回PR前が目安）。
- Template-Version: <UPSTREAM_COMMIT_HASH>
  - 利用開始時に upstream の commit hash に置き換えてください。
- まず更新する項目: プロジェクト概要/技術スタック、主要コマンド、テスト方針、ブランチ/リリース、セキュリティ（Secrets/APIキー）、MCP設定。
- プレースホルダ検査: `rg -n "REPLACE_ME|<PROJECT_NAME>|<TEAM>" || true`

## プロジェクト構成 / モジュール配置
- `docs/`: ドキュメントの中枢。`docs/claude-code/`（Claude Code設定）、`docs/project-context/`（アーキテクチャ・API・ドメイン）、`docs/examples/`（事例）。
- `.claude/`: エージェントのガードレールとスクリプト。`settings.json`（コマンド/ファイルポリシー）、`scripts/deny-check.sh`（カスタム検査）。
- `.devcontainer/`: VS Code Dev Containers による再現性の高い環境。
- `.github/`: PR テンプレート、Dependabot、コードスキャン。
- ルート: `CLAUDE.md`（プロジェクト文脈）、`README.md`、`CONTRIBUTING.md`、`LICENSE`、`.mcp.json`（MCP サーバー）。

## ビルド・テスト・開発コマンド
- セキュリティ検査: `bash .claude/scripts/deny-check.sh` — 危険コマンド/ポリシーを事前検証。
- Dev Container 起動: VS Code →「Reopen in Container」— ツールチェーンを統一。
- テンプレ差分確認: `git fetch upstream && git diff upstream/main --name-status` — 取り込み候補を確認。

## コーディング規約・命名
- Markdown: 見出しは簡潔に、相対リンク（例: `docs/claude-code/README.md`）。
- ファイル命名: `.claude/commands/` は kebab-case（例: `tdd-red.md`, `kairo-design.md`）。
- JSON/JSONC: インデント2スペース。コメントは `.jsonc` のみ。
- Shell: POSIX 互換の `sh`/`bash`。実行権限付与、再実行可能に。

## テスト方針
- 本テンプレートにコード用テスト群は未同梱。以下を確認:
  - ドキュメントのリンク/パス（ローカルで開く）。
  - シェル: 構文検査 `bash -n <script>`、可能ならドライラン。
  - Dev Container がクリーン起動すること。
- 事例は `docs/examples/` に整理して追加。

## コミット / PR ガイドライン
- コミット: 簡潔・命令形。必要に応じて接頭辞（例: `docs:`, `fix:`, `feat:`）。関連変更は1コミットに集約。
- PR: `.github/pull_request_template.md` 準拠。概要/変更点/検証手順/セキュリティ/ロールバックを記載。Issue は `#123` で関連付け。必要に応じスクリーンショット。

## セキュリティ / 設定の要点
- 秘密情報はコミットしない。APIキーは環境変数で管理（例: `export ANTHROPIC_API_KEY=...` を一時設定 or `~/.zshrc` に永続化）。
- `.claude/settings.local.json` は非推奨（読み込みの安定性の観点）。`settings.json` の `env` で環境変数参照に統一。
- `.github/workflows/` にコードスキャンあり。PR 前に `deny-check.sh` をローカル実行。

## エージェント固有の指示
- `CLAUDE.md` を常に最新化（スタック、制約、フロー、用語）。
- 新しいエージェントタスクは `.claude/commands/` に追加し、kebab-case・命令形（例: `tdd-verify-complete.md`）。
- Codex CLI から利用する場合も同様に本ガイドに従い、`README.md` と `CLAUDE.md` を参照。特別な専用設定は不要です。
  - 参考ガイド: `docs/codex-cli/README.md`

---

## プロジェクト固有の上書き
このセクションに、当該プロジェクト特有のルール/例外/運用を記載してください（上流テンプレ差分の取り込みを容易にします）。
