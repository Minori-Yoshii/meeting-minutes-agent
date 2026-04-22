# VSCode + GitHub Copilot MCP連携ガイド

VS Code の GitHub Copilot Chat で MCP サーバーを利用し、Jira/Confluence と連携する手順です。

> **注意**: この機能は新しく、今後手順が変わる可能性があります。

## サントリー端末（Windows）での導入手順

### 1. 事前準備

1. Windowsポータルサイトより以下をインストール
   - JP-VSCode
   - JP-Git
   - JP-Node.js

2. [Claude Code導入手順](https://suntory-wellness.atlassian.net/wiki/spaces/AI1/pages/2032339794/Claude+Code#導入手順)を実施（Claude Codeインストール以外）

3. ブラウザで [Atlassian](https://suntory-wellness.atlassian.net/) にログイン

### 2. VS Code MCP機能の有効化

1. VS Code 設定（`Ctrl + ,`）を開く
2. `chat.mcp.gallery.enabled` を検索し、`true` に設定
3. VS Code を再起動

参考: [VS Code MCP公式ドキュメント](https://code.visualstudio.com/docs/copilot/customization/mcp-servers)

### 3. Atlassian MCPサーバーのインストール

1. 拡張機能（`Ctrl + Shift + X`）で `@mcp atlassian` を検索
2. 「Atlassian MCP Server」をインストール
3. ブラウザで認証を許可

### 4. 接続確認

Copilot Chat（`Ctrl + Shift + I`）で確認：

```text
Confluenceの "DE" スペースにあるページを検索してください
Jiraで最近更新されたチケットを5件教えてください
```

## GitHub MCPの追加設定（任意）

`.vscode/mcp.json` を作成：

```json
{
  "servers": {
    "github-mcp": {
      "type": "http",
      "url": "https://api.githubcopilot.com/mcp"
    }
  }
}
```

## トラブルシューティング

| 問題 | 対処法 |
|------|--------|
| MCPサーバーが認識されない | VS Code再起動、MCP Gallery設定の確認 |
| 認証エラー | ブラウザでAtlassianログイン確認、拡張機能の再インストール |
| データ取得できない | プロンプト形式の確認（URL不可）、Atlassian権限の確認 |

## 関連ドキュメント

- [MCPサーバー設定ガイド](./mcp-servers.md) - Claude Code向け
- [MCP採用決定記録](./MCP-DECISIONS.md)
