# MCPサーバー採用決定記録

## 概要

プロジェクトで採用しているMCPサーバーの決定理由と評価を記録します。

---

## 採用済みMCPサーバー一覧

| ID | サーバー名 | パッケージ | 採用日 | 主な用途 | ステータス |
|----|-----------|-----------|--------|---------|-----------|
| MCP-001 | GitHub | `@modelcontextprotocol/server-github` | 2024-07-12 | Issue/PR操作 | 🔄 CLI移行済 |
| MCP-002 | Atlassian | `mcp-remote` (Atlassian SSE) | 2024-07-12 | Jira/Confluence連携 | ✅ 運用中 |
| MCP-003 | Figma Desktop | HTTP接続 (`127.0.0.1:3845`) | - | デザイン参照 | ✅ 運用中 |
| MCP-004 | Serena | `serena` (oraios/serena) | - | セマンティック解析 | ✅ 運用中 |
| MCP-005 | Chrome DevTools | `chrome-devtools-mcp` | 2025-12-02 | ブラウザデバッグ | ✅ 運用中 |
| MCP-006 | Next DevTools | `next-devtools-mcp` | 2025-12-02 | Next.js開発 | ✅ 運用中 |
| MCP-007 | Playwright | `@playwright/mcp` | 2025-12-02 | ブラウザ自動化 | ✅ 運用中（CLI推奨） |
| MCP-008 | Context7 | HTTP接続 (`mcp.context7.com`) | 2025-12-02 | ライブラリドキュメント検索 | ✅ 運用中 |
| MCP-009 | Playwright CLI (Plugin) | `@playwright/cli` | 2026-02-17 | ブラウザ自動化（CLI） | ⭐ 推奨 |
| MCP-010 | GitHub CLI (`gh`) | `gh` (GitHub CLI) | 2026-02-24 | Issue/PR操作・GitHub API全般 | ⭐ 推奨 |
| MCP-011 | Slack | HTTP接続 (`mcp.slack.com`) | 2026-03-03 | チャンネル検索・メッセージ読み書き | ✅ 運用中 |

> **備考（MCP-010）**: MCPサーバーではなくCLIツールだが、GitHub連携の選定記録として記載

---

## 採用詳細

### MCP-001: GitHub MCP

> 🔄 **CLI移行済（2026-02-24）**: GitHub MCPは廃止し、GitHub CLI (`gh`) に移行しました。詳細は [MCP-010](#mcp-010-github-cli-gh) を参照。

**採用理由**

- Issue/PR操作をAIセッション内で完結（開発効率向上）
- Anthropic公式MCPサーバー（継続的メンテナンス）
- コードレビューワークフローの効率化

**セキュリティ**: Personal Access Token認証、最小権限スコープ（`repo`, `read:org`）推奨

**設定**: [.mcp.json](../../.mcp.json) 参照

---

### MCP-002: Atlassian MCP

**採用理由**

- JiraチケットをAIセッション内で参照・更新（プロジェクト管理統合）
- Atlassian公式提供のMCPエンドポイント
- OAuth 2.0認証による安全な接続

**セキュリティ**: OAuth認証、ユーザー権限に準拠

**設定**: [.mcp.json](../../.mcp.json) 参照

---

### MCP-003: Figma Desktop MCP

**採用理由**

- Figmaデザインから直接情報取得（Design-to-Code効率化）
- デザイントークン（色、フォント等）の抽出
- デザイン確認のコンテキストスイッチ削減
- ローカルHTTP接続による高速レスポンス

**セキュリティ**: ローカル接続（`127.0.0.1:3845`）、Figma Desktopアプリ経由の認証

**前提条件**: Figma Desktopアプリがインストールされ、MCPサーバー機能が有効化されていること

**設定**: [.mcp.json](../../.mcp.json) 参照

---

### MCP-004: Serena MCP

**採用理由**

- シンボル単位のセマンティック解析（トークン効率改善）
- 大規模コードベースでの効率的な検索・編集
- ローカル実行のため外部通信なし

**セキュリティ**: ローカル実行、認証不要、プロジェクトディレクトリのみアクセス

**前提条件**: `uv`（uvx）のインストールが必要

**設定**: [.mcp.json](../../.mcp.json) 参照

---

### MCP-005: Chrome DevTools MCP

**採用理由**

- ブラウザDevToolsとの直接連携（デバッグ効率化）
- ページスナップショット、コンソールメッセージ、ネットワークリクエストの取得
- パフォーマンストレース記録・分析
- スクリーンショット取得、要素操作

**セキュリティ**: ローカル実行、ブラウザとの直接通信

**前提条件**: Chrome/Chromiumブラウザがインストールされていること

**設定**: [.mcp.json](../../.mcp.json) 参照

---

### MCP-006: Next DevTools MCP

**採用理由**

- Next.js開発に特化したサポート（開発効率化）
- Next.js公式ドキュメントの検索・取得
- 開発サーバーのMCPエンドポイント連携
- ブラウザ自動化によるページ検証
- Next.js 16へのアップグレード支援

**セキュリティ**: ローカル実行、Next.js開発サーバーとの連携

**前提条件**: Next.js 16以降のプロジェクトで最大限の機能を利用可能

**設定**: [.mcp.json](../../.mcp.json) 参照

---

### MCP-007: Playwright MCP

**採用理由**

- ブラウザ自動化によるE2Eテスト支援
- ページナビゲーション、要素操作、フォーム入力
- スクリーンショット・スナップショット取得
- 複数タブ管理、ファイルアップロード対応

**セキュリティ**: ローカル実行、認証不要

**前提条件**: Playwrightブラウザのインストール（初回実行時に自動インストール可能）

**設定**: [.mcp.json](../../.mcp.json) 参照

> **💡 推奨**: Claude Code環境ではPlaywright CLI（MCP-009）の利用を推奨します。

---

### MCP-008: Context7 MCP

**採用理由**

- ライブラリ・フレームワークの最新ドキュメントをリアルタイム検索
- バージョン指定による正確なAPIリファレンス取得
- AIの古い知識に依存しない最新情報へのアクセス

**セキュリティ**: 外部HTTP接続（`mcp.context7.com`）、読み取り専用

**設定**: [.mcp.json](../../.mcp.json) 参照

---

### MCP-009: Playwright CLI (Plugin)

> **注記**: 本エントリはMCPサーバーではなく、Plugin Marketplace経由で導入するCLI拡張機能です。設定は `.mcp.json` ではなく `.claude/settings.json` の `extraKnownMarketplaces` で管理します。

**採用理由**

- MCP比約4倍のトークン効率改善（~27k vs ~114k）
- 50以上のCLIコマンドによる包括的なブラウザ操作
- Plugin Marketplace経由でClaude Codeに導入
- Microsoft公式がコーディングエージェント向けにリリース

**MCP-007（Playwright MCP）との関係**

- Playwright MCPはClaude DesktopなどシェルアクセスのないMCPクライアント向けに維持
- Claude Code環境ではPlaywright CLI（本MCP-009）を推奨
- 両者は共存し、環境に応じて使い分ける

**セキュリティ**: ローカル実行、ブラウザとの直接通信、認証不要

**前提条件**: Node.js環境、`/install-plugin playwright-cli` で導入

**設定**: `.claude/settings.json` の `extraKnownMarketplaces` 参照

---

### MCP-010: GitHub CLI (`gh`)

> **注記**: 本エントリはMCPサーバーではなく、GitHub公式CLI (`gh`) です。GitHub連携手段の選定記録として管理します。

**採用理由**

- MCP版（30+ツール定義）と比較してトークン効率が大幅改善（Bash呼び出しのみ）
- keyring管理による安全な認証（PATの平文管理が不要）
- `gh api`で任意のGitHub REST/GraphQL APIを呼べる上位互換
- Claude Code公式が「gh CLI推奨」と明記
- Playwright CLI（MCP-009）採用と同じ判断パターン

**MCP-001（GitHub MCP）との関係**

- GitHub MCPは`.mcp.json`から削除し廃止
- GitHub CLI (`gh`) に一本化
- gh CLIは認証済み環境で即座に利用可能

**セキュリティ**: keyring管理、`gh auth login`による認証、トークン非露出

**前提条件**: `gh` CLIのインストールと `gh auth login` による認証

---

### MCP-011: Slack MCP

**採用理由**

- Slackチャンネルのメッセージ参照・検索をAIセッション内で完結
- メッセージ送信・スレッド返信・キャンバス管理が可能
- Slack公式が提供するMCPサーバー（2026-02-17リリース）
- OAuth認証によるセキュアな接続（トークンの手動管理不要）

**セキュリティ**:
- OAuth認証、ワークスペース管理者の承認制御あり
- 書き込み系ツール（`slack_send_message`等）は`ask`権限に設定し、実行時にユーザー確認を必須化
- AIが社内Slackメッセージにアクセスするため、機密情報の取り扱いに注意

**前提条件**: Slackワークスペースへのアクセス権限、初回OAuth認証、ワークスペース管理者の承認

**設定**: [.mcp.json](../../.mcp.json) 参照

---

## 検討中・不採用

| サーバー名 | ステータス | 理由 |
|-----------|-----------|------|
| （例）Database MCP | 🔍 検討中 | ローカルDB操作の効率化を検討 |

---

## 採用フロー

```text
1. 検討開始 → このドキュメントの「検討中」に追加
2. 検証実施 → 動作確認、セキュリティ評価
3. チーム承認 → #prj-ai-driven-support で共有
4. 採用決定 → 「採用済み一覧」に追加、.mcp.json に反映
```

## セキュリティチェックリスト（採用時）

- [ ] 認証方式の確認（API Key / OAuth / なし）
- [ ] 通信先の確認（どのAPIに接続するか）
- [ ] 最小権限の原則に従った設定
- [ ] トークンの安全な管理（環境変数使用）

---

## 変更履歴

| 日付 | 変更内容 |
|------|---------|
| 2024-07-12 | GitHub/Atlassian MCP採用 |
| - | Figma/Serena MCP採用 |
| 2025-12-02 | Figma MCPをHTTP接続方式（Figma Desktop）に変更 |
| 2025-12-02 | Chrome DevTools/Next DevTools/Playwright/Context7 MCP採用 |
| 2026-02-17 | Playwright CLI（Plugin）採用、Playwright MCPをCLI推奨に変更 |
| 2026-02-24 | GitHub MCP（MCP-001）を廃止、GitHub CLI (`gh`) に移行（MCP-010） |
| 2026-03-03 | Slack MCP採用（MCP-011）、書き込み系ツールをask権限に設定 |

## 関連ドキュメント

- [MCPサーバー設定と活用ガイド](../claude-code/mcp-servers.md) - Claude Code向け設定詳細
- [.mcp.json](../../.mcp.json) - Claude Code用設定ファイル
