# MCPサーバー設定と活用ガイド

## MCP設定を追加したい場合

- [#prj-ai-driven-support](https://suntory-wellness.slack.com/archives/C0996GJ00Q6)のスレッドにて問い合わせ
- 問題なければ各プロジェクトにて.mcp.jsonに反映
- 動作確認が済んだらこのテンプレートに反映し、追加したことをサポートTに連絡
- 他Tがそれをみて追加するかはおまかせ

## 概要

Model Context Protocol (MCP) サーバーおよび外部CLIツール（GitHub CLI等）との連携を行う方法について説明します。

## 基本設定

### .mcp.json の作成
```json
{
  "mcpServers": {
    "server-name": {
      "command": "実行コマンド",
      "args": ["引数1", "引数2"],
      "env": {
        "環境変数名": "値"
      }
    }
  }
}
```

### Claude Code設定での有効化
```json
{
  "enableAllProjectMcpServers": true
}
```

## 事前設定済みMCPサーバー

### GitHub CLI (`gh`) ⭐推奨

> **注記**: GitHub連携はMCPサーバーではなく、GitHub CLI (`gh`) を使用します。
> MCPサーバー（`@modelcontextprotocol/server-github`）は2026-02-24に廃止し、CLIに一本化しました。

**インストール・認証:**
```bash
# インストール（Homebrew）
brew install gh

# 認証（keyring管理 - PATの手動管理不要）
gh auth login
```

**できること:**
- Issue の作成・更新・検索・一覧表示
- Pull Request の作成・レビュー・マージ・チェック確認
- コード検索（`gh search code`）
- 任意のGitHub REST/GraphQL API呼び出し（`gh api`）
- GitHub Actionsのワークフロー管理（`gh run`, `gh workflow`）
- リリース管理（`gh release`）
- Gist管理（`gh gist`）

**主要コマンド:**
```bash
# Issue操作
gh issue list
gh issue create --title "タイトル" --body "本文"
gh issue view 123

# PR操作
gh pr create --title "タイトル" --body "本文"
gh pr list
gh pr view 123
gh pr checks 123

# 任意のAPI呼び出し
gh api repos/{owner}/{repo}/pulls/123/comments

# CI/CDステータス確認
gh run list
gh workflow view
```

**MCPから移行した理由:**
- **トークン効率**: MCP版は30+ツール定義でコンテキストを大量消費。CLIはBash呼び出しのみ
- **セキュリティ**: MCP版はPATを`.mcp.json`に平文記載が必要。CLIはkeyring管理でトークン非露出
- **機能性**: `gh api`で任意のGitHub APIを呼べる上位互換。MCP版は用意されたツールのみ
- **Claude Code公式推奨**: 「For GitHub URLs, prefer using the gh CLI」と明記

> 💡 Playwright CLI（Plugin）採用と同じ判断パターン — MCP版よりCLI版がAIエージェント環境で効率的

### Atlassian MCP
```json
{
  "atlassian": {
    "command": "npx",
    "args": ["-y", "@atlassian/mcp-server"],
    "env": {
      "ATLASSIAN_API_TOKEN": "",
      "ATLASSIAN_DOMAIN": "",
      "ATLASSIAN_USERNAME": ""
    }
  }
}
```

**できること:**
- Jiraイシューの作成・更新・検索
- Confluenceページの作成・更新・検索
- プロジェクト情報の取得
- ワークフローの操作

**環境変数設定:**
```bash
export ATLASSIAN_API_TOKEN="your_api_token"
export ATLASSIAN_DOMAIN="yourcompany.atlassian.net"
export ATLASSIAN_USERNAME="your_email@company.com"
```

### New Relic MCP（プレビュー）
```json
{
  "newrelic": {
    "httpUrl": "https://mcp.newrelic.com/mcp/",
    "oauth": {
      "enabled": true,
      "clientId": "pUWGgnjsQ0bydqCbavTPpw==",
      "authorizationUrl": "https://login.newrelic.com/login",
      "tokenUrl": "https://mcp.newrelic.com/oauth2/token",
      "scopes": ["openid"]
    }
  }
}
```

**できること:**
- New Relicアカウントのダッシュボード一覧取得
- アラートポリシー・条件の確認
- NRQL（New Relic Query Language）によるテレメトリデータのクエリ
- エンティティ（アプリケーション、サービス、ホスト等）の検索・詳細取得
- 直近のイシュー（アラートインシデント）の確認
- デプロイメント影響分析
- ログ分析、トランザクション分析
- ゴールデンメトリクス（スループット、レスポンス時間、エラー率等）の分析

**特徴:**
- OAuth認証によるセキュアな接続
- 自然言語からNRQLクエリへの変換機能
- アラートインテリジェンスによる根本原因分析
- ユーザー影響レポートの生成

**前提条件:**
- New Relicアカウントが必要
- 初回接続時にOAuth認証フローで認可が必要
- New Relicへのインターネット接続が必要

> ⚠️ **プレビュー版に関する注意**
>
> New Relic MCPは現在**プレビュー版**として提供されています。正式リリース後に課金形態が変更される可能性があります。プレビュー期間中の利用状況や今後の料金体系については、New Relicの公式アナウンスをご確認ください。

### Figma Desktop MCP
```json
{
  "figma-desktop": {
    "type": "http",
    "url": "http://127.0.0.1:3845/mcp"
  }
}
```

**できること:**
- Figmaデザインファイルの情報取得
- デザイントークン（色、フォント、スペーシング等）の抽出
- コンポーネント情報の取得
- デザインからコードへの変換支援

**特徴:**
- Figma Desktopアプリとの直接連携
- ローカルHTTP接続による高速レスポンス
- 環境変数不要（Figma Desktopが認証を管理）

**前提条件:**
- Figma Desktopアプリがインストールされていること
- Figma DesktopのMCPサーバー機能が有効化されていること

### Chrome DevTools MCP
```json
{
  "chrome-devtools": {
    "type": "stdio",
    "command": "npx",
    "args": ["chrome-devtools-mcp@0.10.2"],
    "env": {}
  }
}
```

**できること:**
- ページスナップショット（アクセシビリティツリー）の取得
- 要素のクリック、ホバー、ドラッグ操作
- フォーム入力、テキスト入力
- コンソールメッセージの取得
- ネットワークリクエストの監視
- パフォーマンストレースの記録・分析
- スクリーンショットの取得
- JavaScript評価の実行
- ページナビゲーション、リサイズ
- ダイアログ処理

**特徴:**
- Chrome DevToolsとの直接連携
- 詳細なパフォーマンス分析機能
- 複数ページ/タブの管理

**前提条件:**
- Chrome/Chromiumブラウザがインストールされていること
- DevToolsプロトコルが有効なブラウザセッション

> **⚠️セキュリティに関する注意事項**
>
> 本ツールはブラウザ操作を伴うため、既存のログインセッションや機密情報が読み取られるリスクがあります。
> 安全性を確保するため、必ず常用プロファイルとは隔離された環境で実行してください。
> 具体的な実行手順については、下記の起動コマンドを参照し、クリーンな環境での運用を徹底してください。
> ```bash
> # Windowsの場合
> chrome.exe --remote-debugging-port=9222 --user-data-dir="C:\temp\chrome-debug" --incognito
> # Macの場合
> /Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --remote-debugging-port=9222 --user-data-dir=/tmp/chrome-debug --incognito
> ```

### Next DevTools MCP
```json
{
  "next-devtools": {
    "command": "npx",
    "args": ["-y", "next-devtools-mcp@0.3.5"]
  }
}
```

**できること:**
- Next.js公式ドキュメントの検索・取得
- Next.js開発サーバーのMCPエンドポイント連携
- ブラウザ自動化によるページ検証
- Next.js 16へのアップグレード支援
- Cache Componentsモードへの移行支援
- 開発サーバーのエラー診断

**特徴:**
- Next.js開発に特化した機能
- 公式ドキュメントへの即時アクセス
- 開発サーバーとの統合診断

**前提条件:**
- Next.js 16以降で最大限の機能を利用可能
- 開発サーバーが起動していること（MCP連携機能利用時）

### Playwright MCP
```json
{
  "playwright": {
    "type": "stdio",
    "command": "npx",
    "args": ["@playwright/mcp@0.0.48"],
    "env": {}
  }
}
```

**できること:**
- ブラウザの起動・終了
- ページナビゲーション（URL、戻る、進む）
- 要素のクリック、ホバー、ドラッグ&ドロップ
- テキスト入力、フォーム入力
- キー入力、ショートカットキー操作
- スクリーンショット、ページスナップショット取得
- コンソールメッセージ、ネットワークリクエストの取得
- ファイルアップロード
- 複数タブの管理
- ダイアログ処理
- JavaScript評価の実行

**特徴:**
- Playwrightベースの堅牢なブラウザ自動化
- 複数ブラウザ対応（Chrome、Firefox、WebKit、Edge）
- E2Eテスト・検証に最適

**前提条件:**
```bash
# Playwrightブラウザのインストール（初回のみ）
# browser_installツールで自動インストール可能
npx playwright install
```

> **💡 推奨**: Claude Code環境ではPlaywright CLI（Plugin）の利用を推奨します。
> トークン効率が約4倍改善され、50+コマンドが利用可能です。詳細は下記セクションを参照。
> Playwright MCPはClaude DesktopなどシェルアクセスのないMCPクライアント向けに維持します。

### Playwright CLI（Plugin）⭐推奨

Microsoft公式がコーディングエージェント向けにリリースしたCLIベースのブラウザ自動化ツールです。
Claude CodeのようなシェルアクセスのあるAIエージェント環境で最大限の効果を発揮します。

**前提条件**
- `.claude/settings.json` の `extraKnownMarketplaces` に `playwright-cli` エントリが設定済みであること（本テンプレートでは設定済み）

**インストール**
```bash
# Claude Code上で実行（extraKnownMarketplaces のエントリを参照して導入）
/install-plugin playwright-cli
```

**特徴**
- **トークン効率**: MCP比約4倍改善（~27k vs ~114k）
- **50+コマンド**: ナビゲーション、操作、スクリーンショット、ネットワーク制御等
- **セッション管理**: `-s=session-name` で複数セッションを並行管理
- **Plugin配布**: Plugin Marketplace経由でClaude Codeに導入

**主要コマンド**

| カテゴリ | コマンド例 | 説明 |
|---------|-----------|------|
| ナビゲーション | `playwright-cli open <URL>` | ページを開く |
| スクリーンショット | `playwright-cli screenshot --name "home"` | スクリーンショット取得 |
| 操作 | `playwright-cli click --ref <ref>` | 要素クリック |
| フォーム | `playwright-cli fill --ref <ref> --value "text"` | テキスト入力 |
| ページ構造 | `playwright-cli snapshot` | アクセシビリティツリー取得 |
| ネットワーク | `playwright-cli network --filter "api/*"` | リクエスト監視 |

**ブラウザ自動化ツールの使い分けガイド**

| 観点 | Playwright CLI（Plugin） | Playwright MCP（MCPサーバー） | webapp-testing（Skill） |
|------|-------------------------|----------------|---------------------|
| 推奨環境 | Claude Code（シェル利用可） | Claude Desktop（シェル不可） | 複雑なPythonテスト |
| トークン効率 | ⭐ ~27k | ~114k | スクリプト依存 |
| コマンド数 | 50以上 | 制限あり | Playwright API全体 |
| サーバー管理 | なし | なし | with_server.py対応 |
| セットアップ | /install-plugin | .mcp.json設定 | Python環境 |

**セキュリティ**: ローカル実行、ブラウザとの直接通信

**前提条件**: Node.js環境、Chromiumブラウザ（初回実行時に自動インストール）

**設定**: `.claude/settings.json` の `extraKnownMarketplaces` 参照

### Context7 MCP
```json
{
  "context7": {
    "type": "http",
    "url": "https://mcp.context7.com/mcp"
  }
}
```

**できること:**
- ライブラリ・フレームワークのドキュメント検索
- バージョン指定による正確なAPIリファレンス取得
- コード例・使用方法の取得
- 最新のライブラリ情報へのアクセス

**特徴:**
- 外部HTTPサービスとの連携
- 認証不要で即座に利用可能
- AIの知識カットオフに依存しない最新情報

**前提条件:**
- インターネット接続が必要

### Firebase MCP
```json
{
  "firebase": {
    "command": "npx",
    "args": [
      "-y",
      "firebase-tools@latest",
      "mcp"]
  }
}
```

**できること:**
- Firestore データベースの操作（ドキュメントの作成・読取・更新・削除）
- Firebase Authentication のユーザー管理
- Cloud Storage for Firebase のファイル操作
- Firebase Hosting のデプロイ管理
- Cloud Functions for Firebase の操作
- Firebase プロジェクト設定の確認・管理
- セキュリティルールの確認

**特徴:**
- Firebase CLI の実験的MCP機能として提供
- 既存のFirebase CLIの認証情報を利用
- プロジェクト横断的な操作が可能
- リアルタイムデータベース操作をサポート

**前提条件:**
```bash
# Firebase CLIのインストール（未インストールの場合）
npm install -g firebase-tools

# Firebase への認証
firebase login

# プロジェクトの初期化（新規プロジェクトの場合）
firebase init
```

**環境変数設定（オプション）:**
```bash
# 特定のプロジェクトを指定する場合
export FIREBASE_PROJECT="your-project-id"
```

### Slack MCP
```json
{
  "slack": {
    "type": "http",
    "url": "https://mcp.slack.com/mcp",
    "oauth": {
      "clientId": "1601185624273.8899143856786",
      "callbackPort": 3118
    }
  }
}
```

**できること:**
- チャンネルのメッセージ読み取り・検索
- メッセージの送信・スレッド返信
- キャンバスの作成・読み取り
- ユーザープロフィールの取得
- チャンネル・ユーザーの検索
- メッセージのスケジュール送信

**特徴:**
- Slack公式が提供するMCPサーバー
- OAuth認証によるセキュアな接続（トークンの手動管理不要）
- HTTP接続による安定した通信

**前提条件:**
- Slackワークスペースへのアクセス権限
- 初回接続時にOAuth認証フローで認可が必要
- ワークスペース管理者がMCP統合を承認していること

## その他の推奨MCPサーバー

### Database MCP
```json
{
  "database": {
    "command": "npx",
    "args": ["-y", "@modelcontextprotocol/server-sqlite"],
    "env": {
      "DATABASE_URL": "sqlite://./database.db"
    }
  }
}
```

### File System MCP
```json
{
  "filesystem": {
    "command": "npx", 
    "args": ["-y", "@modelcontextprotocol/server-filesystem"],
    "env": {
      "ALLOWED_DIRECTORIES": "/workspace,/tmp"
    }
  }
}
```

## セキュリティ注意事項

### APIトークン管理
- 環境変数として設定（`.env`ファイルは`.gitignore`に追加）
- 最小権限の原則に従う
- 定期的なローテーション
- トークンの暗号化保存を検討

### アクセス制御
```json
{
  "permissions": {
    "ask": [
      "mcp__github__*",
      "mcp__atlassian__*"
    ]
  }
}
```

### 監査とログ
- MCPサーバーの実行ログを定期的に確認
- 異常なAPI呼び出しパターンの監視
- アクセス履歴の記録

## トラブルシューティング

### よくある問題

1. **MCPサーバーが起動しない**
   - Node.jsのバージョン確認
   - 依存関係のインストール状況確認
   - 環境変数の設定確認

2. **認証エラー**
   - APIトークンの有効性確認
   - 権限スコープの確認
   - ドメイン設定の確認

3. **パフォーマンス問題**
   - API呼び出し回数の制限確認
   - レート制限の対応
   - キャッシュの活用検討

## ベストプラクティス

### 開発時
- 開発環境と本番環境で異なるトークンを使用
- テスト用のサンドボックス環境を活用
- MCPサーバーのバージョン管理

### 運用時
- ヘルスチェックの実装
- エラーハンドリングの充実
- モニタリングとアラートの設定
