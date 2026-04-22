# ドキュメント・コンテキスト情報

このディレクトリには、AI駆動開発支援とプロジェクト情報管理のためのドキュメント構造が含まれています。

## 📁 ディレクトリ構成

### [template-sync-guide.md](template-sync-guide.md)
テンプレート同期システムの設計ガイド。適用リポジトリへの変更自動配布の仕組み、設定ファイル仕様、ワークフロー設計、導入手順を記載。

### [claude-code/](claude-code/)
Claude Code固有の設定やベストプラクティスを格納：
- `permissions.md`: 権限設定の詳細ガイド
- `README.md`: Claude Code関連ドキュメントの索引

### [mcp/](mcp/)
MCPサーバーの設定と連携ガイド：
- `mcp-servers.md`: MCPサーバーの設定と活用方法（Claude Code向け）
- `vscode-copilot-mcp.md`: VS Code + GitHub Copilot MCP連携ガイド
- `MCP-DECISIONS.md`: MCPサーバー採用決定記録

### [project-context/](project-context/)
プロジェクト固有のコンテキスト情報を整理：
- `context-template.md`: 新規プロジェクト用テンプレート
- `architecture/`: システムアーキテクチャ図・設計ドキュメント
- `business-rules/`: ビジネスルール・要件定義
- `api-specs/`: API仕様書・スキーマ定義
- `database/`: データベース設計・ER図
- `coding-standards/`: プロジェクト固有のコーディング規約

### [examples/](examples/)
言語・フレームワーク別の活用事例：
- プロジェクトタイプ別のCLAUDE.md例
- 推奨設定ファイルのサンプル
- 実践的なTips・ベストプラクティス

## 🚀 活用方法

### 新規プロジェクト開始時
1. `docs/project-context/context-template.md`をベースに情報を整理
2. `docs/examples/`から類似プロジェクトの事例を参照
3. プロジェクト固有の情報をCLAUDE.mdに反映

### 開発中の参考
- AI開発アシスタントにより具体的なコンテキストを提供
- チーム内での情報共有・オンボーディング資料として活用
- 設計判断の根拠・ドメイン知識の蓄積場所として利用

## 📝 メンテナンス

- 設計変更時は関連ドキュメントも更新
- 定期的な内容の見直し（月1回推奨）
- 古くなった情報の削除・アーカイブ化
- バージョン管理との連携（重要な変更はタグ付け）