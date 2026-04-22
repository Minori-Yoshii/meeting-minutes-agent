# draw.io図作成ガイドライン

$ARGUMENTS

---

## 概要

draw.io（diagrams.net）のXML形式で図を作成します。このガイドラインに従って、PNG出力でも正しく表示される高品質な図を生成してください。

---

## 必須ルール

### 1. フォント設定（最重要）

**`defaultFontFamily`だけでは不十分です。各テキスト要素に明示的に`fontFamily`を追加してください。**

```xml
<!-- mxGraphModelにデフォルトフォントを設定 -->
<mxGraphModel defaultFontFamily="Hiragino Sans" ...>

<!-- 各テキスト要素にも明示的に設定 -->
<mxCell value="テキスト" style="...;fontFamily=Hiragino Sans;..." />
```

**推奨フォント:**
- 日本語: `Hiragino Sans`, `Noto Sans JP`, `Yu Gothic`
- 英語: `Helvetica`, `Arial`

### 2. 矢印の配置（背面配置）

**矢印はXMLの先頭（root直下の最初）に配置してください。** これにより、矢印が他の要素の背面に表示されます。

```xml
<root>
  <mxCell id="0"/>
  <mxCell id="1" parent="0"/>

  <!-- 矢印を先に配置（最背面） -->
  <mxCell id="arrow1" style="edgeStyle=..." edge="1" .../>
  <mxCell id="arrow2" style="edgeStyle=..." edge="1" .../>

  <!-- その後にノードを配置（前面） -->
  <mxCell id="node1" style="rounded=..." vertex="1" .../>
  <mxCell id="node2" style="rounded=..." vertex="1" .../>
</root>
```

### 3. テキストサイズと余白

| 要素 | 推奨設定 |
|------|---------|
| フォントサイズ | 標準の1.5倍（18px程度） |
| 日本語テキスト | 1文字あたり約30-40pxの幅を確保 |
| 矢印とラベルの距離 | 最低20px以上 |

```xml
<!-- フォントサイズ設定例 -->
<mxCell value="ラベル" style="fontSize=18;..." />
```

---

## スタイル設定テンプレート

### 基本ノード

```xml
<!-- 角丸矩形 -->
<mxCell value="処理" style="rounded=1;whiteSpace=wrap;html=1;fontSize=18;fontFamily=Hiragino Sans;" vertex="1" parent="1">
  <mxGeometry x="100" y="100" width="120" height="60" as="geometry"/>
</mxCell>

<!-- ダイアモンド（条件分岐） -->
<mxCell value="条件" style="rhombus;whiteSpace=wrap;html=1;fontSize=18;fontFamily=Hiragino Sans;" vertex="1" parent="1">
  <mxGeometry x="100" y="200" width="80" height="80" as="geometry"/>
</mxCell>
```

### 矢印スタイル

```xml
<!-- 基本矢印 -->
<mxCell style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;fontSize=14;fontFamily=Hiragino Sans;" edge="1" parent="1" source="node1" target="node2">
  <mxGeometry relative="1" as="geometry"/>
</mxCell>
```

---

## 完全なXMLテンプレート

```xml
<mxfile host="app.diagrams.net">
  <diagram name="Page-1" id="diagram1">
    <mxGraphModel dx="1434" dy="836" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="827" pageHeight="1169" math="0" shadow="0" defaultFontFamily="Hiragino Sans">
      <root>
        <mxCell id="0"/>
        <mxCell id="1" parent="0"/>

        <!-- 矢印（最背面）-->
        <mxCell id="edge1" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;fontSize=14;fontFamily=Hiragino Sans;" edge="1" parent="1" source="node1" target="node2">
          <mxGeometry relative="1" as="geometry"/>
        </mxCell>

        <!-- ノード（前面）-->
        <mxCell id="node1" value="開始" style="rounded=1;whiteSpace=wrap;html=1;fontSize=18;fontFamily=Hiragino Sans;fillColor=#dae8fc;strokeColor=#6c8ebf;" vertex="1" parent="1">
          <mxGeometry x="100" y="100" width="120" height="60" as="geometry"/>
        </mxCell>

        <mxCell id="node2" value="処理" style="rounded=1;whiteSpace=wrap;html=1;fontSize=18;fontFamily=Hiragino Sans;fillColor=#d5e8d4;strokeColor=#82b366;" vertex="1" parent="1">
          <mxGeometry x="100" y="200" width="120" height="60" as="geometry"/>
        </mxCell>
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>
```

---

## 図の種類別ガイドライン

### フローチャート

- 開始/終了: 角丸矩形（fillColor=#dae8fc）
- 処理: 矩形（fillColor=#d5e8d4）
- 条件分岐: ダイアモンド（fillColor=#fff2cc）
- 入出力: 平行四辺形

### シーケンス図

- アクター: stickman形状
- ライフライン: 縦の破線
- メッセージ: 水平矢印（ラベル付き）

### アーキテクチャ図

- コンポーネント間の距離: 最低50px
- グループ化: swimlane または container使用
- 色分け: レイヤーごとに統一した配色

---

## 確認フロー

1. **XML作成** → draw.ioファイルとして保存
2. **PNG変換** → `drawio -x -f png -o output.png input.drawio`
3. **目視確認** → フォント、矢印、配置をチェック
4. **修正** → 問題があれば修正して再変換

---

## よくある問題と対処法

| 問題 | 原因 | 対処法 |
|------|------|--------|
| PNG出力でフォントが変わる | fontFamilyが未設定 | 各要素に明示的にfontFamily設定 |
| 矢印がノードの上に表示される | XMLの記述順序 | 矢印をXML先頭に移動 |
| 日本語が途中で改行される | 幅が不足 | ノード幅を広げる（1文字30-40px） |
| ラベルが矢印と重なる | 間隔が狭い | 20px以上の距離を確保 |

---

## 参考リンク

- [draw.io公式ドキュメント](https://www.drawio.com/doc/)
- [draw.io CLI](https://github.com/jgraph/drawio-desktop)
