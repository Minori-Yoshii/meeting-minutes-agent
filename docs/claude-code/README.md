# Claude Code ドキュメント

このディレクトリには、Claude Code固有の設定やベストプラクティスに関するドキュメントを格納しています。

## Claude Code とは

Claude Code は、Anthropic が提供するAI駆動開発環境です。コマンドライン上でClaudeと対話しながら、安全かつ効率的にソフトウェア開発を行うことができます。

## 問い合わせ先

Claude利用における不明点などがあれば、#prj-ai-driven-support にて @ai-drive-support 宛へ問い合わせを行う。

## 基本的な使い方

### 1. インストールと起動

#### 前提条件

**システム要件**:
- **macOS**: macOS 13.0 以上
- **Windows**: Windows 10 以上
  - WSL 1/2 または Git for Windows（bash ベースのインストール手順を利用する場合に必要）
- **Linux**: Ubuntu 20.04+ / Debian 10+
- **RAM**: 4 GB 以上
- **ネットワーク**: インターネット接続が必要

**アカウント要件**:

Claude Code を利用するには、事前に [Anthropic Console](https://console.anthropic.com/) でアカウント作成が必要です。

**注意事項**:

- アカウント登録時は、必ず**サントリードメインのメールアドレス**を使用してください

#### インストール

**macOS / Linux / WSL**

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

Homebrew を利用している場合は、以下のコマンドでもインストール可能です。

```bash
brew install --cask claude-code
```

> **注意**: Homebrew 版は自動アップデートが行われません（native インストール版とは異なり、autoupdater がそもそも機能しない仕様です）。最新機能・セキュリティ修正を取得するには、定期的に以下を手動実行してください：
>
> ```bash
> brew upgrade claude-code
> ```
>
> また、Homebrew はアップグレード後も古いバージョンをディスクに保持します。定期的に以下を実行してディスク容量を解放してください：
>
> ```bash
> brew cleanup claude-code
> ```
>
> なお、新バージョンが Homebrew に反映される前にアップデート通知が表示される場合があります。その際はしばらく待ってから再試行してください。

**Windows PowerShell**

```powershell
irm https://claude.ai/install.ps1 | iex
```

**Windows CMD**

```batch
curl -fsSL https://claude.ai/install.cmd -o install.cmd && install.cmd && del install.cmd
```

> ネイティブインストーラーはバックグラウンドで自動更新されます。インストール後に `claude doctor` でインストール状態を確認できます。

**インストール後の起動**

```bash
# プロジェクトディレクトリで起動
cd your-project
claude
```

> ※ 旧方式の `npm install -g @anthropic-ai/claude-code` は非推奨です。既存のnpmインストールからネイティブに移行するには `claude install` を実行してください。

#### 初回起動時のログイン手順

1. コンソールから Claude Code を起動
2. ログイン方式で **Anthropic Console Account** を選択
3. ブラウザが自動で開き、Anthropic Console での認証画面に遷移（APIの課金画面に遷移する場合もあります）
4. 認証を完了すると、コンソール側でログイン成功メッセージが表示されます
5. Enter キーを押下すると、API Key を利用するかの確認が表示されます
   - 環境変数 `ANTHROPIC_API_KEY` が設定済みの場合、この確認が表示されます
   - Yes を選択することで API Key が優先利用されます

### 2. Claude APIキー設定

APIキーを環境変数へ追加することで、Claudeが自動的に変数を読み込み、API KEYを利用することが可能になります。

#### 推奨: シェル環境変数

- シェルで一時的に環境変数を設定（セッション限定）:

  ```bash
  export ANTHROPIC_API_KEY="sk-ant-api03-XXXXXXXXXXXXXXXXXXXXX"
  ```

- 永続化する場合は `~/.zshrc` (または `~/.bashrc`) に以下を追記し、再ログインまたは `source ~/.zshrc`:

  ```bash
  echo 'export ANTHROPIC_API_KEY="sk-ant-api03-XXXXXXXXXXXXXXXXXXXXX"' >> ~/.zshrc
  source ~/.zshrc
  ```

- Claude Code を起動:

  ```bash
  claude
  ```

- 起動時に `ANTHROPIC_API_KEY` の利用確認が表示されたら Yes を選択。
  ```bash
  Detected a custom API key in your environment                                  
                                                                                
  ANTHROPIC_API_KEY: sk-ant-...XXXXXXXXXXXXXXXXXXXXX                           
                                                                                
  Do you want to use this API key?                                               
                                                                                
  ❯  1. Yes                                                                       
     2. No (recommended) ✔          
  ```
  ※確認画面がでない場合は、`/config`コマンドからAPI KEYの設定を有効化することができます。
  ```bash
  /config

  Configure Claude Code preferences                                                                                                                                                                                   
                                                                                                                                                                                                                      
  ╭─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────╮ 
  │ ⌕ Search settings...                                                                                                                                                                                            │ 
  ╰─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────╯ 
                                                                                                                                                                                                                      
    Auto-compact                              true                                                                                                                                                                    
    Show tips                                 true                                                                                                                                                                    
    Thinking mode                             true                                                                                                                                                                    
    Prompt suggestions                        true                                                                                                                                                                    
    Rewind code (checkpoints)                 true                                                                                                                                                                    
    Verbose output                            false                                                                                                                                                                   
    Terminal progress bar                     true                                                                                                                                                                    
    Default permission mode                   Default                                                                                                                                                                 
    Respect .gitignore in file picker         true                                                                                                                                                                    
    Auto-update channel                       latest                                                                                                                                                                  
    Theme                                     Dark mode                                                                                                                                                               
    Notifications                             Auto                                                                                                                                                                    
    Output style                              default                                                                                                                                                                 
    Language                                  Japanese                                                                                                                                                                
    Editor mode                               normal                                                                                                                                                                  
    Show code diff footer                     true                                                                                                                                                                    
    Model                                     opus                                                                                                                                                                    
    Auto-connect to IDE (external terminal)   false                                                                                                                                                                   
    Claude in Chrome enabled by default       true                                                                                                                                                                    
  ❯ Use custom API key: ${ANTHROPIC_API_KEY}  true     <<< ここがTrueになっていることを確認         
  ```

#### 互換: 旧 `.claude/settings.local.json` について
`settings.local.json` は読み込みタイミング差異によりAPIキーが認識されないケースがあったため廃止予定です。既存ファイルは削除するか空のままで問題ありません。

#### ログイン競合が起きた場合
過去にサブスクリプションキーでログインしていると、起動時に認証選択が表示されます。表示に従い API Key を優先して進めてください。その後 `ANTHROPIC_API_KEY` が優先された旨の警告 (`Auth conflict`) が出ても、環境変数が利用されていれば問題ありません。

<img width="2912" height="1373" alt="image" src="https://github.com/user-attachments/assets/839d5080-b73c-4e7b-b42f-82ef2947cd10" />



<br>



#### APIキー取得方法
1. #prj-ai-driven-support にて @ai-drive-support 宛に問い合わせ及び申請を行ってください。


#### 🔐 APIキーのセキュリティ注意事項

**重要**: APIキーを `.claude/settings.json` に直接ハードコードする必要はありません。環境変数 `ANTHROPIC_API_KEY` を export してください。

**利用制限・禁止事項**：
- **APIキー利用制限**: 月額$200の制限内で利用してください。$200で利用が制限されます。
  - 個人利用ごとの制限ではなく、チームでの制限となるため利用量には注意してください。
- **利用Model制限**: Claude-4-Sonnetのみ利用可。利用料金の関係からOpusの利用は原則禁止とします。
  - チームでの制限のため、チーム内で調整がつくならば利用することは問題ありません。
- 上記制限を超える可能性がある大量処理や高頻度利用は事前承認が必要です
- APIキーをソースコード内にハードコーディングしない
- APIキーをコミット履歴に含めない
- APIキーをチャットやメールで平文共有しない
- APIキーをスクリーンショットに含めない
- 公開リポジトリにAPIキーを含むファイルをプッシュしない

**APIキー漏洩時のリスク**：
- **利用料金の不正請求**: 第三者による無制限のAPI利用で高額請求が発生
- **利用履歴の追跡**: すべてのAPI利用が記録され、機密情報の漏洩可能性
- **アカウント制限**: Anthropicによるアカウント停止や利用制限
- **法的責任**: 不適切な利用による法的問題への関与
- **企業機密の漏洩**: 業務利用時の機密情報流出リスク

**漏洩発覚時の対応**：
**関係者へ報告** - #prj-ai-driven-support にて @ai-drive-support 宛に連絡を行ってください。


### 3. 基本的なワークフロー

```mermaid
graph TD
    A[プロジェクトディレクトリでclaude起動] --> B[CLAUDE.mdを参照してコンテキスト理解]
    B --> C[開発タスクを自然言語で指示]
    C --> D[Claude Codeが実行計画を提案]
    D --> E{権限チェック}
    E -->|許可| F[コード生成・ファイル操作実行]
    E -->|拒否/確認要求| G[ユーザー確認]
    G --> F
    F --> H[結果確認・フィードバック]
    H --> I{タスク完了?}
    I -->|No| C
    I -->|Yes| J[開発完了]
```

### 4. プロジェクト設定の階層構造

```
your-project/
├── CLAUDE.md                    # ← プロジェクトコンテキスト (最重要)
├── .claude/
│   ├── settings.json           # ← セキュリティ設定・権限制御
│   └── scripts/
│       └── deny-check.sh       # ← カスタムセキュリティフック
├── .mcp.json                   # ← MCPサーバー設定 (外部API連携)
└── docs/                       # ← 追加コンテキスト情報
    ├── project-context/        # ← プロジェクト固有情報
    └── claude-code/            # ← Claude Code設定ドキュメント
```

### 5. セキュリティ制御の仕組み

このテンプレートは「二段階セキュリティ制御」を採用しています。これは、より安全かつ柔軟にコマンド実行を管理するための仕組みです。

**二段階制御の目的**

1段階目で一般的な権限管理を行い、2段階目でより細かいカスタムチェックや最終的な危険コマンドのブロックを実現します。これにより、設定ミスや想定外のケースにも対応できる多重防御（Defense in Depth）を実現します。

**各段階の役割**

- `.claude/settings.json`（第1段階）  
  標準的な権限管理をJSON形式で定義します。  
  - 許可/拒否/確認（allow/deny/ask）ルールを設定可能  
  - コマンドやファイルパスごとに細かく制御  
  - プロジェクトメンバー全員で共有・バージョン管理しやすい

- `deny-check.sh`（第2段階）  
  シェルスクリプトで任意のカスタムチェックを実装できます。  
  - settings.jsonで許可されたコマンドも、ここで最終的にブロック可能  
  - より複雑な条件や外部サービス連携による判定も可能  
  - スクリプトの安全性・保守性に注意（誤った実装で全コマンドがブロックされる場合も）

**設定時の注意点・ベストプラクティス**

- まずは `.claude/settings.json` で基本的な制御を徹底しましょう。
- `deny-check.sh` には、特に危険なコマンドや例外的なケースのみを記述するのが推奨です。
- スクリプトは実行権限（chmod +x）を付与し、意図しない挙動がないか十分にテストしてください。
- どちらの設定も、プロジェクトのセキュリティポリシーや運用体制に合わせて定期的に見直しましょう。

具体的な権限設定方法やサンプルについては、[権限設定ガイド](permissions.md) を参照してください。
```mermaid
graph LR
    A[Claude Codeがコマンド実行要求] --> B[.claude/settings.json権限チェック]
    B --> C{allow/denyルール}
    C -->|allow| D[Pre-toolフック実行]
    C -->|deny| E[実行拒否]
    C -->|ask| F[ユーザー確認]
    F --> D
    D --> G[deny-check.shスクリプト実行]
    G --> H{カスタムチェック}
    H -->|Pass| I[コマンド実行]
    H -->|Block| J[実行ブロック]
```

### 6. MCP サーバー連携

このテンプレートでは、GitHub と Atlassian の MCP サーバーが事前設定されています。

詳細な設定方法と活用方法については、[MCPサーバー設定ガイド](mcp-servers.md) を参照してください。

```mermaid
graph TD
    A[Claude Code] --> B[.mcp.json設定読み込み]
    B --> C[MCPサーバー起動]
    C --> D[GitHub MCP]
    C --> E[Atlassian MCP]
    C --> F[その他MCPサーバー]
    
    D --> G[GitHub API]
    E --> H[Jira/Confluence API]
    F --> I[外部サービスAPI]
    
    G --> J[リポジトリ操作・イシュー管理]
    H --> K[チケット管理・ドキュメント更新]
    I --> L[データベース・ファイルシステム等]
```

## 主な機能

### コード生成と編集
- 自然言語での指示に基づく自動コード生成
- 既存コードの理解と修正
- リファクタリングと最適化

### プロジェクト管理
- Git操作（コミット、ブランチ作成、PR作成）
- テスト実行とデバッグ
- ビルドプロセスの自動化

### 外部連携
- GitHub/GitLab連携（イシュー、PR管理）
- Atlassian製品連携（Jira、Confluence）
- データベースやAPI連携

## ベストプラクティス

### CLAUDE.md の重要性
```mermaid
graph TD
    A[CLAUDE.md] --> B[プロジェクト概要]
    A --> C[技術スタック情報]
    A --> D[コーディング規約]
    A --> E[テスト戦略]
    A --> F[開発フロー]
    
    B --> G[コンテキスト理解精度向上]
    C --> G
    D --> H[一貫したコード生成]
    E --> I[品質保証]
    F --> J[効率的な開発]
```

### 段階的な権限設定
1. **開発初期**: 制限的な権限設定でセキュリティ重視
2. **開発中期**: 必要な権限を段階的に追加
3. **開発後期**: プロジェクト固有の最適化

### チーム開発での活用
- 共通のCLAUDE.mdとsettings.jsonの維持
- プロジェクト固有のコンテキスト情報の蓄積
- セキュリティ設定の標準化

## このディレクトリのファイル

- `permissions.md`: 権限設定の詳細ガイド
- `mcp-servers.md`: MCPサーバーの設定と活用方法
- `devcontainer.md`: Dev Container環境の設定ガイド

## 参考リンク

- [Claude Code 公式ドキュメント](https://code.claude.com/docs/ja/overview)
- [Claude Code セットアップガイド](https://code.claude.com/docs/ja/setup)
- [Claude Code GitHub Issues](https://github.com/anthropics/claude-code/issues)
