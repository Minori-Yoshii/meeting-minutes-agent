# Dev Container 環境ガイド

## 概要

VS Code Dev Containers を活用することで、Docker 上で統一された開発環境を簡単に構築できます。このテンプレートでは、AI駆動開発に最適化された安全な開発環境を提供します。

## Dev Container とは

Dev Container は、Visual Studio Code の拡張機能で、Docker コンテナ内で開発環境を構築する技術です。

### 主な利点
- **環境の統一**: チームメンバー間で同じ開発環境を共有
- **簡単セットアップ**: 複雑な依存関係を自動で解決
- **分離性**: ホストシステムに影響を与えない
- **再現性**: 同じ環境をいつでも再構築可能

## 前提条件

### 必要なソフトウェア
- **Docker Desktop 4.20+**
  - [Docker Desktop for Mac](https://docs.docker.com/desktop/install/mac-install/)
  - [Docker Desktop for Windows](https://docs.docker.com/desktop/install/windows-install/)
  - [Docker Engine for Linux](https://docs.docker.com/engine/install/)

- **Visual Studio Code**
  - [VS Code](https://code.visualstudio.com/Download)
  - [Dev Containers拡張機能](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)

### システム要件
- RAM: 8GB以上推奨（16GB以上が理想）
- ストレージ: 20GB以上の空き容量
- CPU: 4コア以上推奨

## 基本的な使用方法

### 初回セットアップ

1. **リポジトリのクローン**
   ```bash
   git clone <your-repository>
   cd your-project
   ```

2. **VS Code で開く**
   ```bash
   code .
   ```

3. **Dev Container で再オープン**
   - VS Code の右下に表示される通知「Reopen in Container」をクリック
   - または、コマンドパレット (Cmd/Ctrl+Shift+P) → "Dev Containers: Reopen in Container"

4. **初期化完了を待つ**
   - Dockerイメージのビルド（初回は5-10分程度）
   - 拡張機能のインストール
   - プロジェクト依存関係のインストール

### 初期設定確認

Dev Container起動後、以下のコマンドで環境が正常に構築されていることを確認してください：

```bash
# 1. Claude CLI の確認
claude --version

# 2. セキュリティ設定の確認
# ファイアウォールが自動実行されることを確認
sudo iptables -L

# 3. 開発ツールの確認
git --version
node --version
npm --version

# 4. セキュリティテスト（基本）
curl -s https://api.github.com/zen    # 成功するはず
curl -s https://example.com           # 失敗するはず（ブロック）
```

### 日常的な使用

```bash
# プロジェクトディレクトリに移動
cd your-project

# VS Code で開く（コンテナ設定を自動認識）
code .

# コンテナ内でターミナルを開く
# VS Code のターミナルは自動的にコンテナ内で実行される
```

### 開発作業時の注意事項

- **テストファーストアプローチを維持**: 必ずテストを先に書いてから実装
- **外部ネットワークアクセス制限**: 許可されていないサイトへのアクセスは自動的にブロック
- **セキュアな環境**: 不正なネットワークアクセスは自動的に検出・ブロック
- **必要に応じて設定確認**: `init-firewall.sh` の設定を確認

## 設定ファイルの詳細

### .devcontainer/devcontainer.json

```json
{
  "name": "AI Development Environment",
  "dockerFile": "Dockerfile",
  "features": {
    "ghcr.io/devcontainers/features/common-utils:2": {
      "installZsh": true,
      "configureZshAsDefaultShell": true
    },
    "ghcr.io/devcontainers/features/git:1": {},
    "ghcr.io/devcontainers/features/github-cli:1": {}
  },
  "customizations": {
    "vscode": {
      "extensions": [
        "GitHub.copilot",
        "GitHub.copilot-chat",
        "ms-python.python",
        "bradlc.vscode-tailwindcss"
      ],
      "settings": {
        "terminal.integrated.shell.linux": "/bin/zsh"
      }
    }
  },
  "forwardPorts": [3000, 8000],
  "postCreateCommand": "bash .devcontainer/post-create.sh",
  "remoteUser": "vscode"
}
```

**設定項目の説明:**
- `name`: コンテナ環境の表示名
- `dockerFile`: 使用するDockerfile
- `features`: 事前定義された機能セットを追加
- `customizations.vscode.extensions`: 自動インストールされるVS Code拡張機能
- `forwardPorts`: ホストにフォワードするポート
- `postCreateCommand`: コンテナ作成後に実行するコマンド

### .devcontainer/Dockerfile

```dockerfile
# Ubuntu 22.04 ベース
FROM mcr.microsoft.com/devcontainers/base:ubuntu-22.04

# システムパッケージの更新
RUN apt-get update && export DEBIAN_FRONTEND=noninteractive \
    && apt-get -y install --no-install-recommends \
        curl \
        git \
        build-essential \
        ca-certificates \
        gnupg \
        lsb-release

# Node.js のインストール (例)
RUN curl -fsSL https://deb.nodesource.com/gpgkey/nodesource.gpg.key | sudo gpg --dearmor -o /usr/share/keyrings/nodesource.gpg \
    && echo "deb [signed-by=/usr/share/keyrings/nodesource.gpg] https://deb.nodesource.com/node_20.x $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/nodesource.list \
    && apt-get update \
    && apt-get install -y nodejs

# UFW ファイアウォール設定（セキュリティ強化）
RUN apt-get install -y ufw \
    && ufw --force reset \
    && ufw default deny outgoing \
    && ufw default deny incoming

# 開発に必要な最小限の通信を許可
COPY init-firewall.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/init-firewall.sh \
    && /usr/local/bin/init-firewall.sh

# 作業ディレクトリの設定
WORKDIR /workspace

# 開発用のユーザー権限設定
RUN usermod -aG sudo vscode
```

### セキュリティ機能

このテンプレートの Dev Container には以下のセキュリティ機能が含まれています：

1. **UFW ファイアウォール**
   - アウトバウンド通信をデフォルト拒否
   - 必要最小限の通信のみ許可
   - 許可されたドメインのみアクセス可能：
     - GitHub API (`api.github.com`)
     - NPM レジストリ (`registry.npmjs.org`)
     - Anthropic API (`api.anthropic.com`)
     - 標準的なパッケージ管理ドメイン

2. **権限制限**
   - 非rootユーザーでの実行
   - sudo権限の制限的な付与
   - `--cap-add=NET_ADMIN` による最小限のネットワーク権限

3. **ネットワーク分離**
   - ホストシステムからの分離
   - ポートフォワーディングの明示的な設定
   - 不正なネットワークアクセスの自動ブロック

### Claude CLI 統合

このテンプレートでは Claude CLI が事前統合されています：

- **zsh with powerline10k theme** - 視覚的に分かりやすいターミナル環境
- **必須開発ツール** - git, gh, fzf, jq などが含まれる
- **永続化機能** - コマンド履歴とClaude設定の自動マウント
- **セッション間データ保持** - 設定情報の維持

## カスタマイズ方法

### 言語・フレームワーク別の設定

#### JavaScript/TypeScript プロジェクト

```json
{
  "features": {
    "ghcr.io/devcontainers/features/node:1": {
      "nodeGypDependencies": true,
      "version": "20"
    }
  },
  "customizations": {
    "vscode": {
      "extensions": [
        "ms-vscode.vscode-typescript-next",
        "esbenp.prettier-vscode",
        "dbaeumer.vscode-eslint"
      ]
    }
  }
}
```

#### Python プロジェクト

```json
{
  "features": {
    "ghcr.io/devcontainers/features/python:1": {
      "version": "3.11",
      "installTools": true
    }
  },
  "customizations": {
    "vscode": {
      "extensions": [
        "ms-python.python",
        "ms-python.flake8",
        "ms-python.black-formatter"
      ]
    }
  }
}
```

#### Go プロジェクト

```json
{
  "features": {
    "ghcr.io/devcontainers/features/go:1": {
      "version": "1.21"
    }
  },
  "customizations": {
    "vscode": {
      "extensions": [
        "golang.go"
      ]
    }
  }
}
```

### データベース連携

#### PostgreSQL を追加する場合

```json
{
  "features": {
    "ghcr.io/devcontainers/features/postgres:1": {
      "version": "15"
    }
  },
  "forwardPorts": [5432]
}
```

#### Redis を追加する場合

```json
{
  "features": {
    "ghcr.io/devcontainers/features/redis:1": {}
  },
  "forwardPorts": [6379]
}
```

## トラブルシューティング

### よくある問題と解決方法

#### 1. コンテナが起動しない

**症状**: "Failed to start Dev Container" エラー

**解決方法**:
```bash
# Docker Desktop が起動していることを確認
docker version

# Docker イメージのキャッシュをクリア
docker system prune -a

# VS Code でコンテナを再ビルド
# Command Palette → "Dev Containers: Rebuild Container"
```

#### 2. 拡張機能が正常に動作しない

**症状**: VS Code 拡張機能が読み込まれない

**解決方法**:
```bash
# コンテナ内で拡張機能を再インストール
# Command Palette → "Developer: Reload Window"

# または devcontainer.json で明示的に指定
"customizations": {
  "vscode": {
    "extensions": ["extension-id"]
  }
}
```

#### 3. ポートフォワーディングが動作しない

**症状**: アプリケーションにブラウザからアクセスできない

**解決方法**:
```json
{
  "forwardPorts": [3000, 8000],
  "portsAttributes": {
    "3000": {
      "label": "Application",
      "visibility": "public"
    }
  }
}
```

#### 4. ネットワークアクセスができない

**症状**: 許可されていないサイトへのアクセスが必要

**解決方法**:
```bash
# ファイアウォール設定を再実行
sudo /usr/local/bin/init-firewall.sh

# 許可されたドメインかどうか確認
curl -s https://api.github.com/zen  # 成功するはず
curl -s https://example.com         # 失敗するはず（ブロック）

# ファイアウォール設定の確認
sudo iptables -L
```

#### 5. Claude CLI が動作しない

**症状**: Claude CLI コマンドが正常に動作しない

**解決方法**:
```bash
# Claude CLI の確認
claude --version

# API設定の確認
claude auth status

# 設定ファイルのマウント確認
env | grep CLAUDE

# Claude設定の再認証
claude auth login
```

### セキュリティテスト

開発環境のセキュリティ設定が正常に動作していることを確認するテスト：

```bash
# 1. 基本的なセキュリティテスト
# 許可されたドメインへのアクセス（成功するはず）
curl -s https://api.github.com/zen
curl -s https://registry.npmjs.org/

# 許可されていないドメインへのアクセス（失敗するはず）
curl -s https://example.com
curl -s https://malicious-site.com

# 2. ファイアウォール設定の確認
sudo iptables -L

# 3. 許可されたドメインリストの確認
ipset list allowed-domains

# 4. ネットワーク設定の確認
ip route

# 5. Claude CLI統合テスト
claude --version
claude auth status
```

#### 4. パフォーマンスが遅い

**症状**: ファイル操作やビルドが遅い

**解決方法**:
```json
{
  "mounts": [
    "source=node_modules,target=${containerWorkspaceFolder}/node_modules,type=volume"
  ]
}
```

### ログの確認方法

```bash
# Dev Container のログを確認
# Command Palette → "Dev Containers: Show Container Log"

# Docker コンテナのログを直接確認
docker logs <container-id>

# Docker イベントの監視
docker events
```

## パフォーマンス最適化

### ベストプラクティス

1. **ボリュームマウントの活用**
   - node_modules などの重いディレクトリをボリュームマウント
   - 頻繁に変更されないデータのキャッシュ化

2. **マルチステージビルドの利用**
   - Dockerfile でのビルドステップの最適化
   - 最終イメージサイズの削減

3. **Docker レイヤーキャッシュの効果的活用**
   - 変更頻度の低いコマンドを先頭に配置
   - .dockerignore の適切な設定

### 推奨設定

```json
{
  "build": {
    "dockerfile": "Dockerfile",
    "context": ".",
    "args": {
      "BUILDKIT_INLINE_CACHE": "1"
    }
  },
  "runArgs": ["--init"],
  "mounts": [
    "source=devcontainer-bashhistory,target=/home/vscode/.bash_history,type=volume"
  ]
}
```

## セキュリティのベストプラクティス

### コンテナセキュリティ

1. **最小権限の原則**
   - 必要最小限のパッケージのみインストール
   - 非rootユーザーでの実行

2. **ネットワークセキュリティ**
   - 不要なポートの開放を避ける
   - ファイアウォール設定の適用

3. **シークレット管理**
   - 環境変数でのシークレット管理
   - .env ファイルの .gitignore への追加

### 推奨セキュリティ設定

```json
{
  "remoteUser": "vscode",
  "containerUser": "vscode",
  "runArgs": [
    "--security-opt", "no-new-privileges:true",
    "--cap-drop", "ALL",
    "--cap-add", "NET_BIND_SERVICE"
  ]
}
```

## 参考リンク

### 公式ドキュメント
- [Dev Containers 公式ドキュメント](https://code.visualstudio.com/docs/devcontainers/containers)
- [devcontainer.json リファレンス](https://containers.dev/implementors/json_reference/)
- [事前定義済み Features](https://github.com/devcontainers/features)

### コミュニティリソース
- [Dev Container Templates](https://github.com/devcontainers/templates)
- [VS Code Dev Containers Examples](https://github.com/microsoft/vscode-dev-containers)

### 関連ドキュメント
- [Claude Code 権限設定ガイド](permissions.md)
- [MCPサーバー設定ガイド](mcp-servers.md)