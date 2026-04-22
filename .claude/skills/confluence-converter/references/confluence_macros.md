# Confluenceマクロ変換対応表

Confluenceの主要マクロとMarkdown変換方法のリファレンス。

## 完全対応マクロ

### コード関連

| マクロ | HTML特徴 | 変換後 |
|--------|----------|--------|
| Code Block | `<ac:structured-macro ac:name="code">` | ` ```lang\ncode\n``` ` |
| No Format | `<ac:structured-macro ac:name="noformat">` | ` ```\ntext\n``` ` |
| Panel | `<ac:structured-macro ac:name="panel">` | `> blockquote` |

### 情報マクロ

| マクロ | HTML特徴 | 変換後 |
|--------|----------|--------|
| Info | `<ac:structured-macro ac:name="info">` | `> **ℹ️ Info:** content` |
| Note | `<ac:structured-macro ac:name="note">` | `> **📝 Note:** content` |
| Warning | `<ac:structured-macro ac:name="warning">` | `> **⚠️ Warning:** content` |
| Tip | `<ac:structured-macro ac:name="tip">` | `> **💡 Tip:** content` |

### リンク・参照

| マクロ | HTML特徴 | 変換後 |
|--------|----------|--------|
| Anchor | `<ac:structured-macro ac:name="anchor">` | `<a id="anchor-name"></a>` |
| Page Link | `<ac:link><ri:page ri:content-title="...">` | `[Title](confluence://spaceKey/pageTitle)` |

## 部分対応マクロ

### 構造マクロ

| マクロ | 変換方法 |
|--------|----------|
| Expand | 折りたたみ解除してフラット化。`<details><summary>` は使わない（互換性考慮） |
| TOC | 目次マクロは除去。代わりに見出し一覧を生成可能 |
| Section / Column | レイアウト情報は除去。コンテンツのみ抽出 |

### テーブル拡張

| マクロ | 変換方法 |
|--------|----------|
| Table Plus | 基本テーブルとして変換 |
| Confluence Table | 結合セルは分離、ヘッダー行を維持 |

## 非対応マクロ（参照変換）

以下のマクロは完全な変換が困難なため、参照リンクに置き換える：

| マクロ | 変換後 |
|--------|--------|
| Jira Issues | `[Jira: PROJECT-123](jira://PROJECT-123)` |
| Draw.io Diagram | `[Diagram: diagram-name](confluence://pageId#diagram)` |
| Gliffy Diagram | `[Diagram: diagram-name](confluence://pageId#gliffy)` |
| Roadmap | `[Roadmap: see original](confluence://pageId)` |
| Calendar | `[Calendar: see original](confluence://pageId)` |

## 除去対象

以下の要素は変換時に除去：

- `<ac:parameter>` タグ（マクロパラメータ）
- `style` 属性
- `class` 属性（構造に影響しないもの）
- 空の `<p>` タグ
- Confluence固有のメタデータ

## HTML変換パターン

### 基本要素

```python
CONVERSION_PATTERNS = {
    # 見出し
    r'<h1[^>]*>(.*?)</h1>': r'# \1',
    r'<h2[^>]*>(.*?)</h2>': r'## \1',
    r'<h3[^>]*>(.*?)</h3>': r'### \1',
    r'<h4[^>]*>(.*?)</h4>': r'#### \1',

    # テキスト装飾
    r'<strong[^>]*>(.*?)</strong>': r'**\1**',
    r'<b[^>]*>(.*?)</b>': r'**\1**',
    r'<em[^>]*>(.*?)</em>': r'*\1*',
    r'<i[^>]*>(.*?)</i>': r'*\1*',
    r'<code[^>]*>(.*?)</code>': r'`\1`',
    r'<del[^>]*>(.*?)</del>': r'~~\1~~',

    # リンク
    r'<a[^>]*href="([^"]*)"[^>]*>(.*?)</a>': r'[\2](\1)',

    # 画像
    r'<img[^>]*src="([^"]*)"[^>]*alt="([^"]*)"[^>]*>': r'![\2](\1)',

    # 水平線
    r'<hr[^>]*>': r'\n---\n',

    # 改行
    r'<br[^>]*>': r'\n',
}
```

### リスト変換

```python
def convert_list(html_list, ordered=False):
    """
    HTMLリストをMarkdownに変換
    ネストしたリストも適切にインデント
    """
    items = []
    indent_level = 0

    for item in parse_list_items(html_list):
        prefix = '  ' * indent_level
        marker = f'{item.index}. ' if ordered else '- '
        items.append(f'{prefix}{marker}{item.text}')

    return '\n'.join(items)
```

### テーブル変換

```python
def convert_table(html_table):
    """
    HTMLテーブルをMarkdownテーブルに変換
    結合セルは分離して処理
    """
    rows = parse_table_rows(html_table)

    # ヘッダー行
    header = '| ' + ' | '.join(rows[0]) + ' |'
    separator = '|' + '|'.join(['---'] * len(rows[0])) + '|'

    # データ行
    body = '\n'.join([
        '| ' + ' | '.join(row) + ' |'
        for row in rows[1:]
    ])

    return f'{header}\n{separator}\n{body}'
```

## 分割アルゴリズム

```python
def split_by_headings(markdown_content, max_section_chars=3000):
    """
    見出しレベルでコンテンツを分割

    1. H1が複数ある場合: H1で分割
    2. H1が1つでH2が複数: H2で分割
    3. それ以外: 分割しない
    """
    h1_count = markdown_content.count('\n# ')
    h2_count = markdown_content.count('\n## ')

    if h1_count > 1:
        return split_at_pattern(markdown_content, r'\n# ')
    elif h2_count > 1:
        return split_at_pattern(markdown_content, r'\n## ')
    else:
        return [markdown_content]
```

## 品質チェック

変換後に以下を検証：

1. **リンク整合性**: 内部リンクが正しく変換されているか
2. **コードブロック**: 言語指定が保持されているか
3. **テーブル構造**: 列数が一致しているか
4. **画像参照**: URLが有効か（相対パスの場合は絶対パスに変換）
