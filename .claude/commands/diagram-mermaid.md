# Mermaid図作成ガイドライン

$ARGUMENTS

---

## 概要

Mermaid記法で図を作成します。LLMでMermaid図を生成する際のベストプラクティスに従い、構文的に正しく、可読性の高い図を生成してください。

---

## 必須ルール

### 1. 図のタイプを明示

必ず最初の行で図のタイプを宣言してください。

```mermaid
flowchart TD
    ...
```

**主要な図のタイプ:**

- `flowchart TD/LR` - フローチャート（上から下/左から右）
- `sequenceDiagram` - シーケンス図
- `classDiagram` - クラス図
- `erDiagram` - ER図
- `stateDiagram-v2` - 状態遷移図
- `gantt` - ガントチャート
- `pie` - 円グラフ
- `graph TD/LR` - グラフ（flowchartの別名）

### 2. 特殊文字のエスケープ

ラベルに特殊文字を含む場合は、引用符で囲んでください。

```mermaid
flowchart TD
    A["開始 (Start)"]
    B["処理: データ取得"]
    C["条件判定?"]
```

**エスケープが必要な文字:**

- 括弧： `(`, `)`
- コロン： `:`
- セミコロン： `;`
- 引用符： `"`, `'`（バックスラッシュでエスケープ）
- 特殊記号： `#`, `&`, `<`, `>`

### 3. ノードIDとラベルの分離

ノードIDは英数字のみ、ラベルは別途指定してください。

```mermaid
flowchart TD
    %% 良い例
    processData["データ処理"]
    checkStatus["ステータス確認"]

    %% 悪い例（日本語をIDに使わない）
    %% データ処理["データ処理"]
```

---

## 図の種類別テンプレート

### フローチャート

```mermaid
flowchart TD
    Start([開始])
    Process1[処理1]
    Decision{条件分岐}
    Process2[処理2]
    Process3[処理3]
    End([終了])

    Start --> Process1
    Process1 --> Decision
    Decision -->|Yes| Process2
    Decision -->|No| Process3
    Process2 --> End
    Process3 --> End
```

**ノード形状:**

- `[テキスト]` - 矩形
- `([テキスト])` - 角丸矩形（開始/終了）
- `{テキスト}` - ダイアモンド（条件分岐）
- `[[テキスト]]` - サブルーチン
- `[(テキスト)]` - データベース
- `((テキスト))` - 円

### シーケンス図

```mermaid
sequenceDiagram
    participant U as ユーザー
    participant F as フロントエンド
    participant B as バックエンド
    participant D as データベース

    U->>F: リクエスト送信
    F->>B: API呼び出し
    B->>D: クエリ実行
    D-->>B: 結果返却
    B-->>F: レスポンス
    F-->>U: 画面表示

    Note over B,D: 認証処理
```

**矢印の種類:**

- `->>` - 実線矢印（同期）
- `-->>` - 破線矢印（レスポンス）
- `-x` - 実線×（失敗）
- `--x` - 破線×

### クラス図

```mermaid
classDiagram
    class User {
        +String id
        +String name
        +String email
        +login()
        +logout()
    }

    class Order {
        +String orderId
        +Date orderDate
        +calculateTotal()
    }

    User "1" --> "*" Order : places
```

### ER図

```mermaid
erDiagram
    USER ||--o{ ORDER : places
    ORDER ||--|{ ORDER_ITEM : contains
    PRODUCT ||--o{ ORDER_ITEM : "is in"

    USER {
        int id PK
        string name
        string email UK
    }

    ORDER {
        int id PK
        int user_id FK
        date order_date
    }
```

### 状態遷移図

```mermaid
stateDiagram-v2
    [*] --> Draft
    Draft --> Review : submit
    Review --> Approved : approve
    Review --> Draft : reject
    Approved --> Published : publish
    Published --> [*]
```

---

## スタイル設定

### ノードのスタイリング

```mermaid
flowchart TD
    A[処理A]
    B[処理B]
    C[処理C]

    style A fill:#f9f,stroke:#333,stroke-width:2px
    style B fill:#bbf,stroke:#333,stroke-width:2px
    style C fill:#bfb,stroke:#333,stroke-width:2px
```

### クラス定義によるスタイリング

```mermaid
flowchart TD
    A[処理A]:::primary
    B[処理B]:::secondary
    C[処理C]:::success

    classDef primary fill:#dae8fc,stroke:#6c8ebf
    classDef secondary fill:#fff2cc,stroke:#d6b656
    classDef success fill:#d5e8d4,stroke:#82b366
```

---

## ベストプラクティス

### 1. 複雑さを制限する

- **1図あたりのノード数**: 最大15-20個
- 複雑な図は複数の図に分割する
- サブグラフを活用してグループ化

```mermaid
flowchart TD
    subgraph Frontend["フロントエンド"]
        UI[UI層]
        State[状態管理]
    end

    subgraph Backend["バックエンド"]
        API[API層]
        Service[サービス層]
    end

    UI --> API
    State --> UI
    API --> Service
```

### 2. 方向を適切に選択

| 方向 | コード | 用途 |
|------|--------|------|
| 上→下 | `TD` or `TB` | 階層構造、フロー図 |
| 左→右 | `LR` | タイムライン、処理フロー |
| 下→上 | `BT` | 依存関係（逆方向） |
| 右→左 | `RL` | 特殊用途 |

### 3. コメントを活用

```mermaid
flowchart TD
    %% ユーザー認証フロー
    %% 作成日: 2024-01-15

    Login[ログイン画面]
    %% 認証処理
    Auth{認証成功?}
```

### 4. 接続線のラベル

```mermaid
flowchart TD
    A --> |"成功"| B
    A --> |"失敗"| C
    A --> |"タイムアウト"| D
```

---

## 確認フロー

1. **Mermaid記法で作成** → コードブロック内に記述
2. **構文チェック** → Mermaid Live Editor または mermaid-cli で確認
3. **レンダリング確認** → 意図通りの図になっているか目視確認
4. **修正** → 問題があれば修正して再確認

**構文チェックコマンド（mermaid-cli）:**

```bash
mmdc -i input.mmd -o output.png
```

---

## よくあるエラーと対処法

| エラー | 原因 | 対処法 |
|--------|------|--------|
| Parse error | 特殊文字がエスケープされていない | 引用符で囲む |
| Duplicate node id | 同じIDを複数回定義 | ユニークなIDを使用 |
| Unknown diagram type | 図タイプの記述ミス | 正しいキーワードを使用 |
| Unexpected token | 構文エラー | 矢印や括弧の形式を確認 |
| Max text size exceeded | ラベルが長すぎる | テキストを短縮 |

### 特殊文字の処理例

```mermaid
flowchart TD
    %% 問題のある記述
    %% A[処理(重要)]  ← エラー

    %% 正しい記述
    A["処理(重要)"]
    B["条件: チェック"]
    C["結果 #1"]
```

---

## AIによる生成時の注意点

1. **出力形式を明確に指定** - 「Mermaid形式で」と明示
2. **図のタイプを指定** - 「フローチャートで」「シーケンス図で」
3. **複雑すぎる図を避ける** - 15ノード以上は分割を検討
4. **生成後の検証を必須とする** - 構文エラーがないか確認
5. **コンテキストを絞る** - 必要な情報のみを提供

---

## 参考リンク

- [Mermaid公式ドキュメント](https://mermaid.js.org/intro/)
- [Mermaid Live Editor](https://mermaid.live/)
- [mermaid-cli（コマンドラインツール）](https://github.com/mermaid-js/mermaid-cli)
