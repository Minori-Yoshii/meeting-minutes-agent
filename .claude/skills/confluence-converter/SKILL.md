---
name: confluence-converter
description: Confluenceページを取得し、Claude Code向けに最適化されたMarkdown形式に変換するスキル。Atlassian MCPサーバー経由でページを取得し、見出しレベルで論理的に分割して読みやすく構造化する。大きなドキュメントを扱いやすいサイズに分割する必要がある場合に使用する。
---

# Confluence Converter

Confluenceページを取得し、Claude Codeが効率的に処理できる形式に変換する。

## 使用条件

- Atlassian MCPサーバーが設定・接続済みであること
- 対象のConfluenceページへのアクセス権があること

## 保持方法

### デフォルト: 会話コンテキスト内で利用

変換したコンテンツは会話内で直接出力し、その場で利用する。ファイルは作成しない。

### オプション: キャッシュファイルとして保存

ユーザーが「保存して」「キャッシュして」と指示した場合、以下のディレクトリに保存：

```text
.cache/confluence/
├── {spaceKey}/
│   ├── {pageId}_{title}.md           # 単一ファイル
│   └── {pageId}_{title}/             # 分割時
│       ├── 00_index.md
│       ├── 01_section1.md
│       └── ...
└── .index.json                       # キャッシュインデックス
```

**キャッシュインデックス構造**:

```json
{
  "pages": {
    "123456": {
      "title": "API仕様",
      "spaceKey": "DEV",
      "cachedAt": "2025-01-15T10:30:00Z",
      "sourceUrl": "https://example.atlassian.net/wiki/...",
      "files": ["DEV/123456_API仕様.md"]
    }
  }
}
```

**注意**: `.cache/` ディレクトリは `.gitignore` に追加することを推奨。

## ワークフロー

### Step 1: ページ情報の取得

ユーザーから以下のいずれかを受け取る：

1. **Confluence URL**: `https://{domain}.atlassian.net/wiki/spaces/{spaceKey}/pages/{pageId}/{title}`
2. **ページID**: 数値のページID
3. **スペースキー + ページタイトル**: 検索して特定

URLからページIDを抽出する場合のパターン：

```regex
/pages/(\d+)/  # ページIDは数値部分
```

### Step 2: MCPでページ取得

Atlassian MCP の `confluence_get_page` または同等のツールを使用：

```text
mcp__atlassian__confluence_get_page(page_id="123456")
```

取得する情報：

- ページ本文（HTML形式）
- タイトル
- 最終更新日時
- 作成者/更新者

### Step 3: HTML → Markdown変換

以下の変換ルールを適用：

#### 見出し変換

| HTML    | Markdown  |
|---------|-----------|
| `<h1>`  | `#`       |
| `<h2>`  | `##`      |
| `<h3>`  | `###`     |
| `<h4>`  | `####`    |

#### リスト変換

| HTML        | Markdown |
|-------------|----------|
| `<ul><li>`  | `-`      |
| `<ol><li>`  | `1.`     |

#### テーブル変換

Confluenceテーブルは可能な限りMarkdownテーブル形式に変換。複雑なテーブル（結合セル等）は構造化テキストで表現。

#### コード変換

| HTML     | Markdown     |
|----------|--------------|
| `<code>` | `` `inline` ``   |
| `<pre>`  | ` ```block``` ` |

#### リンク変換

- 外部リンク: `[text](url)`
- Confluence内部リンク: `[text](confluence://pageId)` 形式で参照を保持

#### 不要要素の除去

- Confluenceマクロのメタデータ
- スタイル属性
- 非表示要素

### Step 4: 見出しレベルで分割

H1またはH2見出しを境界として論理的に分割：

```markdown
---
# セクション1: 概要
source: confluence://123456#section1
---

概要の内容...

---
# セクション2: 詳細
source: confluence://123456#section2
---

詳細の内容...
```

#### 分割ルール

1. **H1で分割**: ページ全体が複数のH1を持つ場合
2. **H2で分割**: H1が1つで、複数のH2がある場合
3. **分割しない**: 見出しが少ない、または全体が短い場合（約3000文字未満）

### Step 5: メタデータ付与

各分割セクションに以下のメタデータを付与：

```yaml
---
title: セクションタイトル
source_page_id: 123456
source_url: https://example.atlassian.net/wiki/...
last_updated: 2025-01-15T10:30:00Z
section_index: 1
total_sections: 5
---
```

### Step 6: 出力

#### 会話内出力（デフォルト）

変換結果を直接メッセージとして出力：

```markdown
# ページタイトル

> Source: https://example.atlassian.net/wiki/...
> Last Updated: 2025-01-15

---

## セクション1

内容...

---

## セクション2

内容...
```

#### キャッシュ保存（オプション）

ユーザーが保存を指示した場合、`.cache/confluence/` に保存：

```text
.cache/confluence/DEV/
├── 123456_API仕様.md           # 小さいページ
└── 789_大規模設計書/           # 大きいページ（分割）
    ├── 00_index.md
    ├── 01_概要.md
    ├── 02_詳細設計.md
    └── 03_実装方針.md
```

## 使用例

### 例1: URLから変換（会話内利用）

```text
ユーザー: このConfluenceページを変換して
https://mycompany.atlassian.net/wiki/spaces/DEV/pages/123456/API仕様

→ MCPでページ取得 → Markdown変換 → 見出しで分割 → 会話内に出力
```

### 例2: キャッシュ保存

```text
ユーザー: このページを変換してキャッシュして
https://mycompany.atlassian.net/wiki/spaces/DOC/pages/789/大規模設計書

→ 変換 → .cache/confluence/DOC/789_大規模設計書/ に保存
```

### 例3: キャッシュから読み込み

```text
ユーザー: 前に変換したAPI仕様を見せて

→ .cache/confluence/.index.json を確認 → 該当ファイルを読み込み → 出力
```

## トラブルシューティング

### MCP接続エラー

Atlassian MCPサーバーが設定されていない場合：

1. プロジェクトの `.mcp.json` または Claude設定を確認
2. Atlassian API トークンの有効性を確認

### 変換品質の問題

複雑なConfluenceマクロは完全に変換できない場合がある：

- 展開/折りたたみマクロ → フラット化して変換
- 埋め込みコンテンツ → リンク参照に変換
- 図表 → 可能な限りテキスト説明を追加

## 参考

- references/confluence_macros.md - Confluenceマクロの変換対応表
