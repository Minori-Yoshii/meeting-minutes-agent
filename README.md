# AI-Driven Development Templates

AI駆動開発（Claude Code など）を安全かつ効率的に進めるためのテンプレート集です。最小限の手間で、ガードレール・コンテキスト共有・再現性の高い開発環境を整備できます。

## 使い方（テンプレート）
- GitHub の「Use this template」で新規リポジトリを作成し、初回 PR 前に `AGENTS.md` と `CLAUDE.md` を必ずプロジェクト向けに更新してください。
- Codex CLI を利用する場合は `docs/codex-cli/README.md` を参照してください。
- 上流テンプレとの差分確認（任意）:
```bash
git remote add upstream https://github.com/<your-org-or-user>/ai-driven-development-templates
git fetch upstream && git diff upstream/main --name-status
```

## ディレクトリ構成（要点）
- `.claude/`: ガードレール設定（`settings.json`）、スクリプト（`scripts/deny-check.sh`）、サブエージェント定義（`agents/`）、カスタムコマンド（`commands/`）、スキル定義（`skills/`）。
- `.claude-plugin/`: プラグインマーケットプレイス設定。
- `.devcontainer/`: VS Code Dev Containers による統一環境。
- `.github/`: PR テンプレート・Dependabot・スキャンワークフロー。
- `docs/`: 設定とナレッジ。`claude-code/`（設定）、`project-context/`（設計・API・用語）、`examples/`（事例）、`codex-cli/`（Codex CLIガイド）、`mcp/`（MCP連携ガイド）、`agent-team-guide.md`（エージェントチーム運用ガイド）。
- `plugins/`: Plugin Marketplace用プラグイン定義。
- ルート: `CLAUDE.md`（文脈の入口）、`AGENTS.md`（運用ガイド）、`.mcp.json`（MCP 連携）、`CONTRIBUTING.md`、`LICENSE`。

## 開発環境（Dev Container）
- VS Code で「Reopen in Container」。依存関係・ツールチェーンを統一できます。
- 詳細は `docs/claude-code/devcontainer.md` を参照してください。

## セキュリティと秘密情報
- 秘密情報はコミットしません。APIキーは環境変数で管理してください（推奨: `export ANTHROPIC_API_KEY=...` をシェルに設定、または `~/.zshrc` 等に追記）。
- `.claude/settings.local.json` への保存は非推奨です。`docs/claude-code/README.md` の方針（環境変数参照）に従ってください。
- 変更前にガードレール検査を実行:
```bash
bash .claude/scripts/deny-check.sh
```

## 文書のカスタマイズ方針
- `AGENTS.md`: テンプレート告知を残しつつ、プロジェクト固有の運用（ブランチ/リリース/コマンド/テスト）を記載。未解消プレースホルダ検査:
```bash
rg -n "REPLACE_ME|<PROJECT_NAME>|<TEAM>" || true
```
- `CLAUDE.md`: 目的・技術スタック・規約・TDD/レビューの流れ・用語集を最小から開始し、必要に応じて拡張。詳細は `docs/project-context/claude-md-guide.md` を参照。

## 対応AI / 連携
- Claude Code（Anthropic）: 本テンプレートの主対象。`CLAUDE.md` と `.claude/settings.json` によるガードレール/運用前提。
- GitHub Copilot: PRレビュー支援の指示を同梱（`.github/copilot-instructions.md`）。補完/チャットは任意活用。
- Codex CLI（OpenAI Codex CLI）: 本テンプレートはツール非依存で利用可能。専用設定不要（`AGENTS.md`/`CLAUDE.md`/ガードレールに準拠）。
  - ガイド: `docs/codex-cli/README.md`
- 備考: OpenAI系（ChatGPT/GPTs）は標準設定なし。必要に応じて MCP 追加や専用設定で拡張可能。

## MCP 連携・CLI ツール・ブラウザ自動化
`.mcp.json` に MCP サーバー設定を記述。最小権限の原則で構成し、`CLAUDE.md` のポリシーと整合させてください。

| ツール | 種別 | 用途 | 備考 |
|--------|------|------|------|
| GitHub CLI (`gh`) | CLI | Issue・PR操作・GitHub API全般 | keyring認証、⭐推奨 |
| Atlassian MCP | MCP | Jira/Confluence連携 | |
| Figma Desktop MCP | MCP | デザインファイル参照 | Figma Desktopアプリ経由 |
| Chrome DevTools MCP | MCP | ブラウザデバッグ | |
| Next DevTools MCP | MCP | Next.js開発支援 | |
| Playwright CLI（Plugin） | Plugin | ブラウザ自動化（⭐推奨） | Plugin Marketplace経由 |
| Playwright MCP | MCP | ブラウザ自動化 | シェル不可環境向け、CLI推奨 |
| Context7 MCP | MCP | ライブラリドキュメント検索 | |
| Firebase MCP | MCP | Firebaseプロジェクト管理 | |
| draw.io MCP | MCP | 図表作成・編集 | |

## サブエージェント機能
Claude Codeのサブエージェント機能を活用するための定義ファイルを `.claude/agents/` に配置しています。

### 提供されるサブエージェント

| エージェント | 用途 | ツール制限 |
|-------------|------|-----------|
| `code-reviewer` | コードレビュー・品質評価 | Read, Grep, Glob（読み取り専用） |
| `test-specialist` | テスト設計・TDDワークフロー | Read, Write, Edit, Bash, Glob, Grep |
| `security-auditor` | セキュリティ監査・脆弱性検出 | Read, Grep, Glob（読み取り専用） |
| `architect` | アーキテクチャ設計・技術選定 | Read, Glob, Grep, WebFetch, WebSearch |

### 使い方
```bash
# 明示的な呼び出し
@code-reviewer このPRをレビューしてください
@test-specialist テストケースを設計してください
@security-auditor セキュリティをチェックしてください
@architect アーキテクチャを設計してください

# エージェント一覧の確認
/agents
```

### エージェントチーム（実験的機能）

複数のClaude Codeインスタンスがチームとして協調動作する機能です。並列コードレビュー、複数モジュールの同時開発、クロスレイヤー調査などに活用できます。詳細は `docs/agent-team-guide.md` を参照してください。

### カスタマイズ

新しいサブエージェントを追加するには `.claude/agents/` に Markdown ファイルを作成します。詳細は `.claude/agents/README.md` を参照してください。

## コントリビューション

- Issue 起票 → Draft PR で早期共有。PR は `.github/pull_request_template.md` に従い、目的・変更点・検証手順・セキュリティ影響を記載してください。

## ライセンス

利用条件は `LICENSE` を参照してください。
