# テンプレート同期システム設計ガイド

テンプレートリポジトリ（`ai-driven-development-templates`）の変更を、適用リポジトリへ自動で取り込む仕組みの設計ドキュメント。

---

## 概要

### 解決する課題

テンプレートから派生した適用リポジトリは、テンプレート側の改善（セキュリティ設定の強化、エージェント定義の更新、devcontainer の改善等）を手動で追従する必要がある。リポジトリ数が増えるほどこの運用コストは膨らみ、適用漏れのリスクも高まる。

### 基本方針

- テンプレートリポジトリで **GitHub Release** を発行する
- 適用リポジトリが **定期的に最新 Release を確認**し、前回取り込んだ Release との差分を計算する
- 差分を `git apply --3way` で適用し、**自動で Pull Request を作成**する
- コンフリクト発生時はマーカー付きで PR を作成し、人間がレビュー・解消する

---

## アーキテクチャ

### 全体フロー

```mermaid
sequenceDiagram
    actor M as テンプレートメンテナー
    participant TR as テンプレートリポジトリ
    participant GH as GitHub Releases
    participant AR as 適用リポジトリ
    actor D as 適用リポジトリ開発者

    M->>TR: main にマージ + タグ push
    TR->>GH: release.yml が Release 自動作成

    Note over AR: 週次 cron or workflow_dispatch
    AR->>GH: 最新 Release タグを確認
    GH-->>AR: v1.2.0（新しいタグあり）

    AR->>TR: git fetch --tags
    AR->>DS: git diff（前回タグ..最新タグ）で patch 生成
    AR->>DS: .template-sync.yml で除外フィルタリング
    AR->>DS: git apply --3way で patch 適用

    alt コンフリクトなし
        AR->>DS: PR 作成（label: template-sync）
    else コンフリクトあり
        AR->>DS: マーカー付き PR 作成（label: template-conflict）
    end

    AR->>DS: .template-sync-state.yml を更新

    D->>AR: PR をレビュー・マージ
```

### コンポーネント構成

```
テンプレートリポジトリ（本リポジトリ）
├── template-manifest.yml              # 配布対象ファイルの宣言
└── .github/workflows/release.yml      # Release 発行ワークフロー

適用リポジトリ
├── .template-sync.yml                 # 同期設定（除外パターン等）
├── .template-sync-state.yml           # 最後に取り込んだタグの記録（自動更新）
└── .github/workflows/template-sync.yml  # 同期処理本体
```

---

## 技術選定

### 差分適用アプローチ

| アプローチ | 長所 | 短所 | 判定 |
|-----------|------|------|------|
| `git remote + merge` | git 標準機能のみ | upstream コミットが履歴に混入。操作が複雑 | 不採用 |
| `git subtree` | 単一リポジトリで完結 | 部分除外が困難。運用知識のハードルが高い | 不採用 |
| **`git diff + git apply --3way`** | **適用対象を柔軟に制御可能。コンフリクト検出が明示的** | コンテキスト行の不一致で失敗する可能性あり（`--3way` で緩和） | **採用** |
| copier / cruft | 変数置換・除外設定が豊富 | Python 依存。設定/ドキュメント主体のテンプレートにはオーバースペック | 不採用 |
| repo-file-sync-action | シンプル | 適用先のカスタマイズを完全上書きする | 不採用 |

**採用理由**: 本リポジトリは Markdown/JSON/YAML/Bash が主体で、Jinja2 テンプレートエンジンは不要。git ネイティブな方式が最もシンプルかつ環境依存がない。

### 適用リポジトリへの通知方式

| 方式 | 長所 | 短所 | 判定 |
|------|------|------|------|
| `repository_dispatch` | リアルタイム | テンプレート側が全適用リポジトリを管理する必要あり | 不採用 |
| **`scheduled polling + workflow_dispatch`** | **テンプレート側が適用先を知らなくてよい。自律的** | 最大で polling 間隔分の遅延 | **採用** |
| GitHub Releases Webhook | 組織管理を一元化できる | Organization admin 権限が必要 | 不採用 |

**採用理由**: 適用リポジトリの追加・削除に対してテンプレート側の設定変更が不要になる。緊急時は `workflow_dispatch` で即時対応可能。

---

## 設定ファイル仕様

### `template-manifest.yml`（テンプレートリポジトリ側）

テンプレートリポジトリのルートに配置し、適用リポジトリへの配布対象ファイルを宣言する。

```yaml
version: "1"

# 配布対象ファイル群
distribute:
  # セキュリティ・ガードレール（常に上書き）
  - path: ".claude/scripts/deny-check.sh"
    update_policy: "always"        # カスタマイズ不要なファイルは常に上書き

  # エージェント定義（差分適用）
  - path: ".claude/agents/**"
    update_policy: "merge"         # デフォルト: 差分のみ適用

  # devcontainer 設定
  - path: ".devcontainer/**"
    update_policy: "merge"

  # GitHub Actions ワークフロー
  - path: ".github/workflows/**"
    update_policy: "merge"

  # プラグイン群
  - path: "plugins/**"
    update_policy: "merge"

  # ドキュメント
  - path: "docs/claude-code/**"
    update_policy: "merge"
  - path: "docs/mcp/**"
    update_policy: "merge"

# 配布対象外（適用先がカスタマイズすることを前提とするファイル）
exclude_from_distribution:
  - "README.md"
  - "CLAUDE.md"
  - "AGENTS.md"
  - "LICENSE"
  - "template-manifest.yml"
  - ".template-sync*"
  - "docs/project-context/**"
```

#### `update_policy` の説明

| ポリシー | 挙動 |
|---------|------|
| `merge` | `git apply --3way` で差分のみ適用。適用先のカスタマイズを尊重する |
| `always` | 常にテンプレート側のファイルで上書き。セキュリティ系ファイルに推奨 |

### `.template-sync.yml`（適用リポジトリ側）

適用リポジトリのルートに配置する。このファイルの存在が「同期に参加している」ことを示す。

```yaml
# テンプレートリポジトリとの同期設定

template:
  repository: "your-org/ai-driven-development-templates"
  default_branch: "main"

sync:
  # 前回取り込んだリリースタグ（自動更新される。手動編集も可）
  last_synced_tag: "v1.0.0"

  # 同期対象から除外するパス（glob 形式）
  exclude:
    - "README.md"
    - "CLAUDE.md"
    - ".template-sync.yml"
    - ".template-sync-state.yml"
    - "docs/project-context/**"

  # 除外設定を無視して強制上書きするパス
  force_update:
    - ".github/workflows/scanoss-code-scan.yml"

  # PR 作成設定
  pull_request:
    base_branch: "main"
    title_prefix: "chore(template-sync):"
    labels:
      - "template-sync"
    assignees: []
    reviewers: []
    draft: false

  # コンフリクト発生時の挙動
  on_conflict:
    # "pr_with_markers": コンフリクトマーカー付きで PR 作成
    # "skip":            コンフリクトファイルをスキップして残りを適用
    # "fail":            ワークフローをエラーにして通知
    strategy: "pr_with_markers"
    additional_labels:
      - "template-conflict"
      - "needs-manual-merge"
```

### `.template-sync-state.yml`（適用リポジトリ側・自動更新）

同期ワークフローが自動更新する。手動編集で同期ポイントのリセットも可能。

```yaml
# WARNING: このファイルは template-sync ワークフローが自動更新します
last_synced:
  tag: "v1.1.0"
  commit_sha: "7e5abcc..."
  synced_at: "2026-03-21T10:00:00Z"
  applied_files:
    - ".github/dependabot.yml"
    - ".devcontainer/devcontainer.json"
  skipped_files:
    - "README.md"
  conflicted_files: []
```

---

## ワークフロー設計

### テンプレートリポジトリ側: `.github/workflows/release.yml`

```yaml
name: Template Release

on:
  push:
    tags:
      - 'v*.*.*'

permissions:
  contents: write

jobs:
  create-release:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Get previous tag
        id: prev-tag
        run: |
          PREV=$(git tag --sort=-version:refname | sed -n '2p')
          echo "tag=${PREV}" >> $GITHUB_OUTPUT

      - name: Generate changelog
        run: |
          git log ${{ steps.prev-tag.outputs.tag }}..HEAD \
            --pretty=format:"- %s (%h)" \
            --no-merges > CHANGELOG_FRAGMENT.md

      - name: Create GitHub Release
        uses: softprops/action-gh-release@v2
        with:
          body_path: CHANGELOG_FRAGMENT.md
          make_latest: true
```

### 適用リポジトリ側: `.github/workflows/template-sync.yml`

```yaml
name: Template Sync

on:
  schedule:
    - cron: '0 0 * * 1'        # 毎週月曜 UTC 0:00（JST 9:00）
  workflow_dispatch:
    inputs:
      target_tag:
        description: '取り込むリリースタグ（例: v1.2.0）。空欄で最新'
        required: false
        default: ''

permissions:
  contents: write
  pull-requests: write

jobs:
  sync:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout downstream repo
        uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Install yq
        uses: mikefarah/yq@master

      - name: Read sync config
        id: config
        run: |
          if [ ! -f .template-sync.yml ]; then
            echo "skip=true" >> $GITHUB_OUTPUT
            exit 0
          fi
          TEMPLATE_REPO=$(yq '.template.repository' .template-sync.yml)
          LAST_TAG=$(yq '.last_synced.tag' .template-sync-state.yml 2>/dev/null || echo "")
          echo "template_repo=${TEMPLATE_REPO}" >> $GITHUB_OUTPUT
          echo "last_tag=${LAST_TAG}" >> $GITHUB_OUTPUT

      - name: Get latest template release
        id: release
        if: steps.config.outputs.skip != 'true'
        env:
          GH_TOKEN: ${{ secrets.TEMPLATE_SYNC_PAT }}
        run: |
          TARGET_TAG="${{ inputs.target_tag }}"
          if [ -z "${TARGET_TAG}" ]; then
            TARGET_TAG=$(gh release view \
              --repo ${{ steps.config.outputs.template_repo }} \
              --json tagName -q '.tagName')
          fi
          echo "target_tag=${TARGET_TAG}" >> $GITHUB_OUTPUT

          if [ "${TARGET_TAG}" = "${{ steps.config.outputs.last_tag }}" ]; then
            echo "already_latest=true" >> $GITHUB_OUTPUT
          fi

      - name: Fetch template and compute diff
        if: >
          steps.config.outputs.skip != 'true' &&
          steps.release.outputs.already_latest != 'true'
        env:
          GH_TOKEN: ${{ secrets.TEMPLATE_SYNC_PAT }}
        run: |
          LAST_TAG=${{ steps.config.outputs.last_tag }}
          TARGET_TAG=${{ steps.release.outputs.target_tag }}
          TEMPLATE_REPO=${{ steps.config.outputs.template_repo }}

          git remote add template \
            "https://x-access-token:${GH_TOKEN}@github.com/${TEMPLATE_REPO}.git"
          git fetch template --tags

          git show "template/${TARGET_TAG}:template-manifest.yml" \
            > /tmp/template-manifest.yml

          PATHS=$(yq -r '.distribute[].path' /tmp/template-manifest.yml | tr '\n' ' ')
          git diff "template/${LAST_TAG}" "template/${TARGET_TAG}" \
            -- ${PATHS} > /tmp/template.patch || true

          echo "Patch size: $(wc -l < /tmp/template.patch) lines"

      - name: Apply patch
        id: apply
        if: >
          steps.config.outputs.skip != 'true' &&
          steps.release.outputs.already_latest != 'true'
        run: |
          TARGET_TAG=${{ steps.release.outputs.target_tag }}
          BRANCH="template-sync/${TARGET_TAG}"

          git config user.name "github-actions[bot]"
          git config user.email "github-actions[bot]@users.noreply.github.com"
          git checkout -b "${BRANCH}"

          if git apply --3way /tmp/template.patch; then
            echo "conflict=false" >> $GITHUB_OUTPUT
          else
            echo "conflict=true" >> $GITHUB_OUTPUT
          fi

          echo "branch=${BRANCH}" >> $GITHUB_OUTPUT

      - name: Update state file and commit
        if: >
          steps.config.outputs.skip != 'true' &&
          steps.release.outputs.already_latest != 'true'
        run: |
          TARGET_TAG=${{ steps.release.outputs.target_tag }}

          cat > .template-sync-state.yml << EOF
          last_synced:
            tag: "${TARGET_TAG}"
            commit_sha: "$(git rev-parse "template/${TARGET_TAG}")"
            synced_at: "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
          EOF

          git add .
          git commit -m "chore(template-sync): sync to ${TARGET_TAG}" || true

      - name: Push and create PR
        if: >
          steps.config.outputs.skip != 'true' &&
          steps.release.outputs.already_latest != 'true'
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        run: |
          TARGET_TAG=${{ steps.release.outputs.target_tag }}
          CONFLICT=${{ steps.apply.outputs.conflict }}
          BRANCH=${{ steps.apply.outputs.branch }}

          git push origin "${BRANCH}"

          LABELS="template-sync"
          BODY="## テンプレート同期 ${TARGET_TAG}

          **前回リリース:** \`${{ steps.config.outputs.last_tag }}\`
          **今回リリース:** \`${TARGET_TAG}\`

          ### 確認事項
          - [ ] 変更内容をレビューする
          - [ ] プロジェクト固有のカスタマイズが上書きされていないか確認する
          - [ ] テストを実行して動作を確認する"

          if [ "${CONFLICT}" = "true" ]; then
            LABELS="${LABELS},template-conflict,needs-manual-merge"
            BODY="${BODY}

          ### コンフリクト
          一部ファイルでコンフリクトが発生しました。
          \`<<<<<<<\` マーカーを検索して手動解消してください。"
          fi

          gh pr create \
            --base main \
            --head "${BRANCH}" \
            --title "chore(template-sync): ${TARGET_TAG} を取り込む" \
            --body "${BODY}" \
            --label "${LABELS}"
```

---

## コンフリクト対応

### コンフリクトが発生しやすいファイルと対策

| ファイル | リスク | 推奨対策 |
|---------|--------|---------|
| `CLAUDE.md` | 各プロジェクトで大幅カスタマイズ | `exclude` のデフォルトに含める |
| `README.md` | プロジェクト固有の内容 | `exclude` のデフォルトに含める |
| `.claude/agents/*.md` | エージェント定義の追記 | `merge` ポリシーで `--3way` マージ |
| `.devcontainer/devcontainer.json` | extensions 追加等 | `merge` ポリシーで差分適用 |
| `.github/workflows/*.yml` | 適用先固有の job 追加 | `merge` ポリシー。セキュリティ系は `force_update` |

### `--3way` オプションの重要性

`git apply --3way` を使用すると:

- patch のコンテキスト行が一致しなくても、git オブジェクト DB で 3-way マージを試みる
- コンフリクト箇所は `<<<<<<< ours / >>>>>>> theirs` 形式でファイルに残る
- `.rej` ファイルではなくファイル内マーカーになるため、PR レビューで確認しやすい

---

## セキュリティ

### PAT 管理

| Secret 名 | 用途 | 最小権限 |
|-----------|------|---------|
| `TEMPLATE_SYNC_PAT` | テンプレートリポジトリの Release 取得・git fetch | Fine-grained PAT: `Contents: Read`, `Metadata: Read` |
| `GITHUB_TOKEN` | 適用リポジトリ内の PR 作成・push | 自動提供（追加設定不要） |

- テンプレートリポジトリが **Public** の場合、`TEMPLATE_SYNC_PAT` は不要
- Fine-grained PAT はテンプレートリポジトリのみにスコープを限定する
- PAT の有効期限は 90 日を推奨（定期的なローテーション）

### ワークフロー権限の最小化

```yaml
permissions:
  contents: write        # ブランチ作成・push に必要
  pull-requests: write   # PR 作成に必要
```

---

## 導入手順

### Phase 1: テンプレートリポジトリ側の整備

1. `template-manifest.yml` を作成し配布対象ファイルを宣言する
2. `.github/workflows/release.yml` を追加する
3. 最初の GitHub Release（`v1.0.0`）を発行する

### Phase 2: 適用リポジトリへの導入

1. `.template-sync.yml` を適用リポジトリのルートに配置する
2. `.template-sync-state.yml` に現在のタグを記録する
3. `TEMPLATE_SYNC_PAT` を適用リポジトリの Secret に設定する（Private テンプレートの場合）
4. `.github/workflows/template-sync.yml` を配置する

> **注意**: 同期ワークフロー自体は初回のみ手動コピーが必要。以降は同期対象に含めることで自動更新される。

### Phase 3: 運用安定化

1. `template-conflict` ラベルを Branch Protection Rule と組み合わせてコンフリクト PR のマージを防止する
2. `template-manifest.yml` の `exclude_from_distribution` を実態に合わせてチューニングする
3. PAT のローテーション運用を確立する

---

## 運用ガイド

### テンプレートメンテナー向け

#### Release の発行手順

```bash
# 1. main ブランチの最新を確認
git checkout main && git pull

# 2. セマンティックバージョニングでタグを作成
git tag v1.2.0

# 3. タグを push（release.yml が自動で GitHub Release を作成）
git push origin v1.2.0
```

#### 配布対象の変更

新しいファイルを配布対象に追加する場合は `template-manifest.yml` を更新する。

### 適用リポジトリ開発者向け

#### 同期 PR が来たら

1. PR の差分を確認し、プロジェクト固有のカスタマイズが壊れていないか確認する
2. `template-conflict` ラベルがある場合は、コンフリクトマーカーを検索して手動解消する
3. テストを実行して問題がないことを確認する
4. マージする

#### 同期を手動で実行する

GitHub Actions の「Template Sync」ワークフローから `workflow_dispatch` で手動実行できる。特定のタグを指定して取り込むことも可能。

#### 同期ポイントのリセット

`.template-sync-state.yml` の `tag` を変更して commit すると、次回の同期はそのタグとの差分から計算される。

---

## 技術決定記録（ADR）

| 日付 | 決定事項 | 理由 |
|------|---------|------|
| 2026-03-21 | `git apply --3way` を採用 | Python 依存を避け、git ネイティブで最もシンプル |
| 2026-03-21 | scheduled polling 方式を採用 | テンプレート側が適用先を管理する必要がなく自律的 |
| 2026-03-21 | `template-manifest.yml` で配布対象を宣言制に | 「何を配布するか」の責務をテンプレート側に集約 |
| 2026-03-21 | Fine-grained PAT（Read-only）で管理 | 最小権限の原則。Classic PAT の過剰権限を回避 |
