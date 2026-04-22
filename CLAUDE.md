# CLAUDE.md - AI駆動開発ガイド

<language>Japanese</language>
<character_code>UTF-8</character_code>

## 🤖 AI開発環境指示（重要）

**このプロジェクトでは以下を厳守してください：**

- **テストファーストアプローチを必須とする** - コード実装前に必ずテストを書く
- **よく使うコマンドセクションのコマンドを優先使用する** - プロジェクト固有のコマンドを活用
- **決定された技術スタックに従う** - プロジェクト概要の技術スタックを基準とする
- **TDD戦略セクションの方針を遵守する** - テストカバレッジと品質基準を満たす
- **AIセッション管理ルールを必須遵守** - 最小責務とブランチ運用を厳格に実行

### 🔒 AIセッション管理ルール（必須）

**セッション単位の責務制御**
- ✅ **セッションごとに最小単位の責務を決定して実行する**
- ✅ **機能が大きすぎる場合は適切に分割する**

> **運用モードの選択**: 以下の2つのモードから選択してください。デフォルトは「自動化モード」です。

| | 承認モード | 自動化モード（デフォルト） |
|---|---|---|
| **commit** | ⚡ タスク完了時にcommit提案を行い、ユーザーの承認を得る | ⚡ タスク完了時にcommitを自動実行する |
| **push** | ❌ git pushは禁止 - commitまでに止める | ⚡ featureブランチへのpushを自動実行する |
| **PR作成** | ❌ 人間が手動実行 | ⚡ push後にPR作成まで自動実行する |
| **commit→push→PR** | — | ⚡ **タスク完了時にcommit→push→PR作成まで一連で自動実行する** |
| **mainへのpush** | ❌ 禁止 | ❌ 禁止（pre-pushフック+deny-checkで二重防御） |
| **Worktree** | 任意（`git checkout -b` も可） | ❗ **必須** — 変更作業セッションでは必ず `EnterWorktree` で開始する |
| **適したチーム** | 厳密なレビュー体制のチーム | AI開発フローの効率を重視するチーム |

**ブランチ運用ルール**

> **Worktree運用**: 承認モードでは任意、自動化モードでは必須です。複数AIエージェントが同時に作業する場合、同一ディレクトリで作業すると変更が競合します。`EnterWorktree` を使うとworktreeで物理的にディレクトリを分離し、競合を根本的に排除できます。
>
> 💡 **質問・調査のみのセッション（ファイル変更なし）ではworktree不要**です。

| | 承認モード（標準ブランチ運用） | 自動化モード（Worktree運用・必須） |
|---|---|---|
| **ブランチ作成** | `git checkout -b feature/機能名` | `EnterWorktree` でworktreeに入る（ブランチ自動作成） |
| **作業完了時** | 手動でブランチを切り替え | `ExitWorktree` で退出 |
| **並列作業** | ブランチ切替が必要で競合リスクあり | 物理的にディレクトリ分離、競合なし |
| **原則** | 1ブランチ = 1PR = 1機能 | 1 worktree = 1ブランチ = 1PR = 1機能 |

- ✅ **タスク計画をAIに練らせてからgit commitまで実行**

**禁止事項**
- ❌ **mainブランチでの直接作業は禁止**
- ❌ **複数機能を1つのブランチ/worktreeで実装することは禁止**
- ❌ **main/masterへの直接pushは禁止**（自動化モードでもfeatureブランチのみ許可）
- ❌ **未テストコードのcommitは禁止**
- ❌ **自動化モードでは `git checkout -b` による手動ブランチ作成は禁止** — 必ず `EnterWorktree` 経由でブランチを作成する

**ファイル移動・削除の運用ルール**
- ❌ **AIはファイル削除権限を持たない**（権限設定により`rm`は拒否される）
- ✅ **ファイル移動時は、移動元ファイルを専用の一時ディレクトリに集約する**
  - 例: `_to-delete/` 配下に移動元ファイルを移動
- ✅ **ユーザーにディレクトリごとの削除を依頼する**（`rm -rf _to-delete/`）
- ✅ **移動先にファイルを作成してから、移動元を一時ディレクトリに移す**（データ消失防止）

**コード作成時の優先順位：**

| | 承認モード | 自動化モード（Worktree運用） |
|---|---|---|
| 1 | セッション責務の明確化とブランチ作成 | セッション責務の明確化と `EnterWorktree` でworktreeに入る |
| 2 | 既存のコーディング規約に従う | 既存のコーディング規約に従う |
| 3 | プロジェクトの技術選択（ADR）を確認・遵守 | プロジェクトの技術選択（ADR）を確認・遵守 |
| 4 | テスト→実装→リファクタリング→commit提案 の順序を守る | テスト→実装→リファクタリング→commit→push→PR作成→`ExitWorktree` の順序を守る |

### 🤖 サブエージェント活用ルール

**利用可能なサブエージェント**
- `code-reviewer` - コードレビュー時に委譲（Read専用）
- `test-specialist` - テスト設計・実装時に委譲
- `security-auditor` - セキュリティ監査時に委譲（Read専用）
- `architect` - アーキテクチャ設計時に委譲

**委譲ルール**
- ✅ コードレビュー依頼 → `@code-reviewer` に委譲する
- ✅ テスト設計・作成依頼 → `@test-specialist` に委譲する
- ✅ セキュリティチェック依頼 → `@security-auditor` に委譲する
- ✅ 設計・アーキテクチャ依頼 → `@architect` に委譲する
- ✅ 複雑なタスクは早期にサブエージェントに委譲してコンテキストを節約する
- ❌ 複数のWrite権限エージェントを同時実行しない

### 🤝 エージェントチーム活用ルール（実験的機能）

**前提条件**
- ✅ `.claude/settings.json` の `env` に `"CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS": "1"` が設定されていること

**エージェントチームとは**
- **協調動作**: 複数のClaude Codeインスタンスがチームとして動作する機能
- **並列実行**: リーダーが作業を分割し、チームメンバーが独立実行
- **直接通信**: サブエージェントと異なり、メンバー間で通信が可能

**サブエージェントとの使い分け**
- **サブエージェント**: 結果のみ必要な単発タスク（低トークンコスト）
- **エージェントチーム**: 議論・協力が必要な複雑タスク（高トークンコスト）

**利用推奨シーン**
- ✅ 並列コードレビュー（セキュリティ/パフォーマンス/テスト観点を分担）
- ✅ 複数の独立モジュールの同時開発
- ✅ 競合する仮説での調査・デバッグ
- ✅ フロントエンド/バックエンド/テストのクロスレイヤー作業

**運用ルール**
- ✅ ファイル競合を避けるため、チームメンバーごとに担当ファイルを分割する
- ✅ チームメンバーには十分なコンテキストをスポーンプロンプトで提供する
- ✅ タスクは自己完結型の適切なサイズに分割する
- ✅ 複雑・リスクの高いタスクはプラン承認を要求する
- ✅ エージェントチームの場合、ファイル分割により複数Write権限メンバーの同時実行を許容する
- ❗ **並列実行時は `isolation: "worktree"` を必須とする** — 各メンバーが独立したgit worktreeで作業することでファイル競合を根本的に排除する
- ❌ 同一ファイルを複数メンバーが同時編集しない（worktree利用時はブランチ単位で分離されるため自然に回避）
- ❌ チームを長時間無人で放置しない

**起動の仕組み**
- ✅ Claude Codeがタスクの性質（複雑さ・並列性の必要性）を総合的に判断してチームを構成する
- ✅ 「エージェントチームを構成して」等の表現と担当・観点の明示が判断材料となる
- 💡 特定のキーワードで確定的に起動するわけではなく、モデルの総合判断による
- 💡 意図通りにチーム編成されない場合は、プロンプトをより具体的にする

**プロンプト例（詳細は [docs/agent-team-guide.md](./docs/agent-team-guide.md) を参照）**

```text
エージェントチームを構成して、src/auth/ 配下のユーザー認証機能を包括的にレビューしてください。
以下の観点で並行してチェック：
- セキュリティ監査: OWASP Top 10準拠、脆弱性検出
- コード一貫性: 既存パターンとの統一、規約遵守
- テスト設計: カバレッジ評価、不足領域の特定
```

> 💡 その他のプロンプト例（並列開発、クロスレイヤー調査、並列デバッグ等）は [docs/agent-team-guide.md](./docs/agent-team-guide.md) を参照してください。

**プロンプトのポイント**
- ✅ 「エージェントチームを構成して」というフレーズを含める
- ✅ メンバーごとの担当・観点を明示する
- ✅ 担当ファイル/ディレクトリを指定してファイル競合を防ぐ
- ✅ 期待する成果物（報告形式、出力内容）を定義する

---

## 🚀 クイックスタート（プロジェクト固有化チェックリスト）

### Phase 1: 基本設定（プロジェクト開始時・5分）
- [ ] **プロジェクト名と概要を記載** → [プロジェクト概要](#プロジェクト概要)セクション
- [ ] **使用技術を1つ選択** → 他の言語セクションを削除
- [ ] **よく使うコマンドを設定** → [よく使うコマンド](#よく使うコマンド)セクション

### Phase 1.5: 運用モード選択（任意・3分）
- [ ] **自動化モード（デフォルト）のままでOKならスキップ**
  - ❗ **自動化モードではWorktree運用が必須** — 変更作業セッションでは必ず `EnterWorktree` で開始する
  - `deny-check.sh` が main/master ブランチへのpushを自動ブロックします（二重防御）
- [ ] **承認モードに切り替える場合** → `.claude/settings.json` を以下のように変更:
  - `permissions.allow` から `"Bash(git push:*)"`, `"Bash(gh:*)"` を削除
  - `permissions.deny` から `"Bash(git push --force:*)"`, `"Bash(git push -f:*)"` を削除
  - `permissions.deny` に `"Bash(git push:*)"` を追加

### Phase 2: チーム合意（開発開始前・15分）
- [ ] **テストフレームワーク選択** → [TDD戦略とテスト方針](#TDD戦略とテスト方針)
- [ ] **コーディング規約確定** → [コーディング規約](#コーディング規約)
- [ ] **CI/CD設定** → [CI/CD設定](#CI/CD設定)

### Phase 3: 運用最適化（開発中・継続）
- [ ] **技術決定を記録** → [技術決定記録](#技術決定記録ADR)
- [ ] **よくある問題を蓄積** → [トラブルシューティング](#トラブルシューティング)

---

## 🔧 よく使うコマンド
```bash
# --- 自動化モード（デフォルト・Worktree運用）---
# ❗ 変更作業は必ずEnterWorktreeでworktreeに入ってから開始する
# worktreeに入るとブランチが自動作成される（git checkout -b は使わない）
git status                        # 変更状況確認
git add .                         # ステージング
git commit -m "feat: ユーザー認証機能を追加"
git push -u origin ブランチ名      # featureブランチへのpush（mainは禁止）
gh pr create --title "タイトル" --body "説明"  # PR作成
# 作業完了後はExitWorktreeで退出する
# 注意: main/masterへの直接pushはpre-pushフック+deny-checkで二重防御

# VS Code + devcontainer環境
code .                            # VS Codeで開く → 「Reopen in Container」を選択

# セキュリティチェック
./.claude/scripts/deny-check.sh   # 拒否パターンテスト
cat .claude/settings.json         # 権限設定確認

# GitHub CLI（GitHub操作 ⭐推奨 — ghコマンド）
gh issue list                     # Issue一覧
gh issue create                   # Issue作成
gh pr create                      # PR作成
gh pr list                        # PR一覧
gh pr view 123                    # PR詳細
gh api repos/{owner}/{repo}/...   # 任意のGitHub API呼び出し
# 認証: gh auth login（keyring管理、PAT不要）
# 詳細: docs/mcp/mcp-servers.md の GitHub CLI セクション

# Playwright CLI（ブラウザ操作 ⭐推奨 — Plugin Marketplace方式）
# インストール: /install-plugin playwright-cli
# 設定参照: .claude/settings.json の extraKnownMarketplaces
# 詳細: docs/mcp/mcp-servers.md の Playwright CLI（Plugin）セクション
# 注意: Playwright MCP（.mcp.json）はシェル不可環境向けに併存

# --- 承認モードの場合 ---
# git checkout -b feature/機能名     # 新機能ブランチ作成
# git commit はユーザー承認後に実行、git pushは禁止

# ドキュメント更新
# README.md, CLAUDE.md, DEVCONTAINER.mdの編集
```

---

## プロジェクト概要

**プロジェクト名**: AI-Driven Development Templates  
**概要**: AI駆動開発（Claude Code等）での効率的で安全な開発を支援する汎用プロジェクトテンプレート集

**技術スタック**
- 言語: Bash (スクリプト), Markdown (ドキュメント)
- 設定: JSON (AI開発環境設定), Docker (開発環境)
- 開発環境: VS Code Dev Containers
- AI連携: GitHub CLI (gh), MCPサーバー (Atlassian等)
- セキュリティ: UFW Firewall, カスタムフック

**主要機能**
- AI駆動開発のTDD戦略とテスト方針テンプレート
- セキュアなAI開発環境設定（.claude/settings.json + deny-check.sh）
- 外部API連携設定（GitHub CLI, Atlassian MCP等）
- セキュアな開発環境テンプレート（devcontainer対応）
- 多言語対応のAI開発プロジェクト構造ガイド

## 開発環境セットアップ

### 基本環境
```bash
# テンプレートプロジェクトの要件
Git 2.30+              # バージョン管理
VS Code               # 開発環境（devcontainer対応）
Docker Desktop        # コンテナ環境（devcontainer用）
Claude Code           # AI駆動開発CLI
```

### 初回セットアップ

**1. リポジトリクローン**
```bash
git clone https://github.com/[username]/ai-driven-development-templates.git
cd ai-driven-development-templates
```

**2. VS Code + devcontainer（推奨）**
```bash
code .
# VS Codeで「Reopen in Container」を選択
# 初回はDockerイメージのビルドに数分かかります
```

**3. ローカル環境での利用**
```bash
# CLAUDE.mdをプロジェクトに合わせてカスタマイズ
# .claude/settings.jsonで権限設定を調整
# 必要に応じてテンプレートファイルを他プロジェクトにコピー
```

**4. npmプロジェクトのサプライチェーン攻撃対策（推奨）**

npmプロジェクトでは `.npmrc` に `min-release-age` を設定することを推奨します。公開から一定日数が経過していないパッケージのインストールを防ぎ、サプライチェーン攻撃のリスクを軽減します。本テンプレートにはサンプルの `.npmrc` を同梱しています。

```bash
# .npmrc（プロジェクトルートに配置 — テンプレート同梱済み）
min-release-age=3
```

- **要件**: npm v11.10.0以上
- **効果**: `npm install` / `npm ci` 実行時に自動適用（AI・人間・CI問わず）
- **注意**: 緊急のセキュリティパッチ適用が最大3日遅れる可能性あり（トレードオフ）
- **従来の `before` との違い**: `before` は絶対日付で手動更新が必要だが、`min-release-age` は相対日数で運用不要
- **`npx` にも適用**: プロジェクトルートに `package.json` を配置することで、`npx` 実行時にも `.npmrc` の `min-release-age` が確実に参照される（`.mcp.json` の `npx` 実行 MCP サーバーにも有効）

## TDD戦略とテスト方針

### テスト戦略（t-wadaベストプラクティス準拠）

**テストピラミッド**
- **Unit Tests (70%)**: 個々の関数・メソッドの単体テスト
- **Integration Tests (20%)**: モジュール間の結合テスト
- **E2E Tests (10%)**: エンドツーエンドのユーザーシナリオテスト

**TDDサイクル**
1. **Red**: 失敗するテストを書く
2. **Green**: テストが通る最小限のコードを書く
3. **Refactor**: コードを改善する

### 必須テスト確認事項

**開発時の必須チェック**
- [ ] すべてのテストが通ること
- [ ] テストカバレッジが80%以上であること
- [ ] 新機能には対応するテストが存在すること
- [ ] エラーケースのテストが含まれていること

**テストコマンド（テンプレートプロジェクト用）**

**ドキュメント検証**
```bash
# Markdownリンクチェック
# markdown-link-check *.md

# 設定ファイル構文チェック
cat .claude/settings.json | jq .  # JSON構文確認
cat .devcontainer/devcontainer.json | jq .

# セキュリティスクリプトテスト
./.claude/scripts/deny-check.sh "rm -rf /"  # 拒否パターンテスト
```

**実プロジェクトでの利用例**
```bash
# JavaScript/TypeScript
npm test

# Python  
pytest

# Go
go test ./...

# Rust
cargo test
```

### テスト作成ガイドライン

**テストの命名規則**
- テストファイル: `*.[test|spec].[拡張子]` または `test_*.py` (Python)
- テスト名: `should_[期待する動作]_when_[条件]`
- 例: `should_return_user_data_when_valid_id_provided`

**テストの構造（AAA パターン）**

**JavaScript/TypeScript**
```javascript
describe('機能名', () => {
  test('should_期待する動作_when_条件', () => {
    // Arrange: テストデータの準備
    const input = createTestData();
    
    // Act: テスト対象の実行
    const result = targetFunction(input);
    
    // Assert: 結果の検証
    expect(result).toBe(expectedValue);
  });
});
```

**Python**
```python
import pytest

class TestFeature:
    def test_should_期待する動作_when_条件(self):
        # Arrange: テストデータの準備
        input_data = create_test_data()
        
        # Act: テスト対象の実行
        result = target_function(input_data)
        
        # Assert: 結果の検証
        assert result == expected_value
```

**Go**
```go
func TestFeature_Should期待する動作_When条件(t *testing.T) {
    // Arrange: テストデータの準備
    input := createTestData()
    
    // Act: テスト対象の実行
    result := targetFunction(input)
    
    // Assert: 結果の検証
    if result != expectedValue {
        t.Errorf("Expected %v, got %v", expectedValue, result)
    }
}
```

**テストケース設計**
- **正常系**: 期待通りの入力での動作確認
- **異常系**: 不正な入力やエラー条件での動作確認
- **境界値**: 最小値、最大値、境界付近での動作確認

## コーディング規約

### 言語別命名規則

**JavaScript/TypeScript**
- 変数・関数: `camelCase`
- 定数: `UPPER_SNAKE_CASE`
- クラス: `PascalCase`
- ファイル: `kebab-case.js` または `PascalCase.tsx`

**Python**
- 変数・関数: `snake_case`
- 定数: `UPPER_SNAKE_CASE`
- クラス: `PascalCase`
- ファイル: `snake_case.py`

**Go**
- 変数・関数: `camelCase` (非公開), `PascalCase` (公開)
- 定数: `PascalCase` または `camelCase`
- ファイル: `snake_case.go`

**Java**
- 変数・関数: `camelCase`
- 定数: `UPPER_SNAKE_CASE`
- クラス: `PascalCase`
- ファイル: `PascalCase.java`

### コードスタイル

**共通原則**
- リンター/フォーマッターの設定に従う
- プロジェクトの既存スタイルに合わせる
- 一貫性を保つ

**推奨ツール**
- JavaScript/TypeScript: ESLint + Prettier
- Python: Black + flake8 + isort
- Go: gofmt + staticcheck (または golangci-lint)
- Rust: rustfmt + clippy
- Java: Checkstyle + SpotBugs

### 関数設計原則
- 単一責任の原則に従う
- 純粋関数を優先する（副作用を避ける）
- 関数は短く、理解しやすく保つ（概ね20行以内）
- 早期リターンを使用して条件分岐を減らす
- 意味のある名前を付ける

## 開発フロー

### 新機能開発手順
1. **要件整理**: 機能の仕様を明確にする
2. **テスト設計**: テストケースを先に設計する
3. **Red**: 失敗するテストを書く
4. **Green**: テストが通る最小限の実装
5. **Refactor**: コードの改善とリファクタリング
6. **統合テスト**: 他の機能との結合確認
7. **E2Eテスト**: エンドツーエンドでの動作確認

### デバッグ方針
- テストファーストアプローチでバグを再現
- 単体テストレベルで問題を特定
- ログ出力よりもテストでの検証を優先
- デバッガーの活用

### Git運用制御ルール

**ブランチ戦略（厳格遵守）**

> 選択した運用モード（承認/自動化）に応じて適用してください。

| | 承認モード | 自動化モード（Worktree必須） |
|---|---|---|
| **ブランチ作成** | `git checkout -b feature/機能名` | `EnterWorktree` でworktreeに入る（自動作成） |
| **原則** | 1ブランチ = 1PR = 1機能 | 1 worktree = 1ブランチ = 1PR = 1機能 |

- ❌ **mainブランチでの直接開発は絶対禁止**

**コミット制御**

| | 承認モード | 自動化モード |
|---|---|---|
| **commit** | ⚡ タスク完了ごとにcommit提案→ユーザー承認 | ⚡ タスク完了ごとにcommitを自動実行 |
| **push** | ❌ git pushは禁止 - commitで停止 | ⚡ featureブランチへのpushを自動実行する |
| **PR作成** | ❌ 人間が手動実行 | ⚡ push後にPR作成まで自動実行する |
| **一連フロー** | — | ⚡ **commit→push→PR作成を一連で自動実行する** |

- ✅ **コミット前に必ずテストを実行**
- ✅ **意味のあるコミットメッセージを記載**

**AI指示における制御**
- ✅ **AIにタスク計画を立案させる**

| | 承認モード | 自動化モード |
|---|---|---|
| **計画実行後** | commit提案→ユーザー承認を待つ | commit→push→PR作成まで自動実行する |
| **push/PR** | 人間が手動実行 | featureブランチへのpush+PR作成はAIが実行 |
| **セッション終了時** | commit提案状況を報告 | 作成したPRのURLを報告 |

## 制約事項・注意点

### 必須事項
- **テストなしでのコミット禁止**
- 全テストが通らない状態でのプッシュ禁止
- テストカバレッジの維持（最低80%）
- コードレビューの実施

### パフォーマンス考慮
- 重い処理は非同期化を検討
- データベースアクセスの最適化
- 不要な処理の回避
- メモリリークの防止

### セキュリティ
- 入力値の検証を必須とする
- 機密情報のハードコーディング禁止
- 適切なエラーハンドリングの実装
- 依存関係の脆弱性チェック
- **npmプロジェクトでは `.npmrc` に `min-release-age` を設定する**（サプライチェーン攻撃対策）

## 🛠️ トラブルシューティング

### 基本的な対処フロー

1. **「よく使うコマンド」セクションのコマンドで状況再現**
2. **該当技術の標準的な修復コマンド実行**
3. **環境設定（.env等）の確認**
4. **プロジェクト固有の問題は技術決定記録（ADR）に追加**

### テンプレートプロジェクト修復コマンド

**devcontainer環境リセット**
```bash
# VS Codeでコンテナをリビルド
# Command Palette > "Dev Containers: Rebuild Container"

# または手動でDockerイメージを削除
docker system prune -f
```

**設定ファイル復旧**
```bash
# .claude/settings.jsonを初期状態に戻す
git checkout HEAD -- .claude/settings.json

# devcontainer設定を復旧
git checkout HEAD -- .devcontainer/
```

**権限問題の解決**
```bash
# スクリプト実行権限を確認・修正
chmod +x .claude/scripts/deny-check.sh
chmod +x .devcontainer/init-firewall.sh
```

> **重要**: プロジェクト固有の問題と解決策は、実際に発生した際に「技術決定記録」セクションに記録してください。

## CI/CD設定

### 基本的なCI設定例

**GitHub Actions (.github/workflows/ci.yml)**
```yaml
name: CI

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Setup Node.js  # または適切な言語のセットアップ
        uses: actions/setup-node@v4
        with:
          node-version: '18'
      - name: Install dependencies
        run: npm ci
      - name: Run tests
        run: npm test
      - name: Check coverage
        run: npm run test:coverage
```

## 参考資料

### TDD・テスト関連
- [t-wadaのTDDベストプラクティス](https://t-wada.hatenablog.jp/)
- [Test Driven Development: By Example](https://www.amazon.co.jp/dp/0321146530)

### devcontainer環境
- [DEVCONTAINER.md](./DEVCONTAINER.md) - devcontainer環境の詳細ガイド

### 言語・フレームワーク別
- [JavaScript/TypeScript公式ドキュメント](https://developer.mozilla.org/ja/)
- [Python公式ドキュメント](https://docs.python.org/ja/)
- [Go公式ドキュメント](https://golang.org/doc/)
- [Rust公式ドキュメント](https://doc.rust-lang.org/)
- [Java公式ドキュメント](https://docs.oracle.com/en/java/)

### コーディング規約
- [Google Style Guides](https://google.github.io/styleguide/)
- [Airbnb JavaScript Style Guide](https://github.com/airbnb/javascript)
- [PEP 8 -- Style Guide for Python Code](https://www.python.org/dev/peps/pep-0008/)

## 📝 技術決定記録（ADR: Architecture Decision Records）

| 日付 | 決定事項 | 理由 | 影響 |
|------|---------|------|------|
| (例) 2024-07-12 | devcontainer + UFW採用 | セキュリティ強化とアウトバウンド制御 | ネットワーク制限による安全な開発環境 |
| (例) 2024-07-12 | deny-check.shによる二段階制御 | Claude Code権限制御の補完 | 危険コマンドの確実なブロック |
| (例) 2025-01-15 | commit実行をユーザー承認制に変更 | AIの自動commit防止、より細かい制御実現 | commit実行前にユーザーが内容確認・選択可能 |
| 2026-02-17 | Playwright CLI（Plugin）採用 | MCP比4倍のトークン効率、50+コマンド、Plugin Marketplace配布 | MCPと共存、CLIを推奨アプローチとする |
| 2026-02-24 | GitHub MCPを廃止、GitHub CLI(`gh`)に統一 | トークン効率改善、セキュリティ向上（keyring管理）、Claude Code公式推奨 | `.mcp.json`からGitHub MCP削除、gh CLIに一本化 |
| 2026-02-28 | npmプロジェクトで `min-release-age` 設定を推奨 | サプライチェーン攻撃対策、npm v11.10.0で追加された相対日数指定機能 | `.npmrc` にmin-release-age=3を設定、CI含む全npm install操作に自動適用 |
| 2026-03-03 | `package.json` 追加で `.npmrc` のルート固定 | `npx` 実行時にサブディレクトリから `.npmrc` を確実に参照させるため | `.mcp.json` の `npx` 実行MCPサーバーにも `min-release-age` が適用される |
| 2026-03-18 | 承認モード/自動化モードの2モード制を導入 | push+PR自動化の実運用知見を反映、チームの成熟度に応じた選択肢を提供 | 自動化モード選択時はfeatureブランチへのpush+PR作成をAIが自動実行 |
| 2026-03-21 | デフォルト運用モードを自動化モードに変更 | 実運用でWorktree+自動push/PR作成が標準化、承認モードの利用実績が少ない | settings.jsonのデフォルトをgit push許可・force push拒否に変更、Worktree必須化 |
| 2026-03-18 | Worktree運用を推奨オプションとして追加 | 複数AIエージェント同時作業時の変更競合を物理的に排除 | `EnterWorktree`/`ExitWorktree`経由のブランチ管理、`git checkout -b`禁止（Worktree利用時） |
| 2026-03-18 | エージェントチーム並列実行時にgit worktree（`isolation: "worktree"`）を必須化 | ファイル競合の根本排除、ブランチ分離による安全な並列作業 | 各エージェントが独立worktreeで作業、1worktree=1ブランチ=1PRの原則と整合 |
| 2026-03-18 | ファイル移動・削除の運用ルールを追加 | AI環境でのrm権限制限に対応、データ消失防止 | `_to-delete/`ディレクトリ集約パターン、ユーザーへの一括削除依頼フロー |
| 2026-03-21 | テンプレート同期システム設計（git apply --3way + scheduled polling） | 適用リポジトリへのテンプレート変更自動配布。Python依存を避けgitネイティブ方式を採用 | Release発行→適用リポジトリpolling→差分適用→自動PR作成のフロー確立。詳細: [docs/template-sync-guide.md](./docs/template-sync-guide.md) |
| | | | |
