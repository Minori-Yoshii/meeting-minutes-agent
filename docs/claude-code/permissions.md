# Claude Code 権限設定ガイド

## 概要

`.claude/settings.json`で設定できる権限制御について説明します。

## 基本構造

```json
{
  "permissions": {
    "allow": ["許可するパターン"],
    "deny": ["拒否するパターン"],
    "ask": ["確認が必要なパターン"],
    "defaultMode": "default"
  }
}
```

## パターンの記述方法

### ツール制限
- `Bash(コマンド:*)`: 特定のコマンドを許可/拒否
- `Read(パス)`: ファイル読み込みを制御
- `Write(パス)`: ファイル書き込みを制御

### ワイルドカード
- `*`: 任意の文字列
- `**`: 任意のディレクトリ階層

## セキュリティのベストプラクティス

### 推奨deny設定
```json
"deny": [
  "Bash(sudo:*)",
  "Bash(rm:*)", 
  "Bash(rm -rf:*)",
  "Read(.env*)",
  "Read(**/*token*)",
  "Read(**/*key*)",
  "Write(.env*)",
  "Write(**/secrets/**)"
]
```

### セキュリティレベル別設定例

#### レベル1: 基本セキュリティ
```json
{
  "permissions": {
    "deny": [
      "Bash(sudo:*)",
      "Bash(rm -rf:*)",
      "Read(.env*)",
      "Write(.env*)"
    ]
  }
}
```

#### レベル2: 中程度のセキュリティ
```json
{
  "permissions": {
    "allow": [
      "Bash(ls:*)",
      "Bash(cat:*)",
      "Bash(npm:*)",
      "Bash(git status)",
      "Bash(git diff)"
    ],
    "deny": [
      "Bash(sudo:*)",
      "Bash(rm:*)",
      "Bash(git push:*)",
      "Read(.env*)",
      "Read(**/*key*)",
      "Write(.env*)"
    ]
  }
}
```

#### レベル3: 高セキュリティ
```json
{
  "permissions": {
    "allow": [
      "Read(src/**)",
      "Read(docs/**)",
      "Write(src/**)",
      "Write(docs/**)"
    ],
    "deny": ["*"],
    "ask": [
      "Bash(*)",
      "Read(*)",
      "Write(*)"
    ]
  }
}
```

## トラブルシューティング

### よくある問題

1. **権限が厳しすぎて開発が困難**
   - `defaultMode: "plan"` を設定して計画モードを活用
   - 必要な権限を段階的に `allow` に追加

2. **意図しないファイルへのアクセス**
   - より具体的なパスパターンを使用
   - `ask` を活用して確認を求める

3. **フックが期待通りに動作しない**
   - フックの実行権限を確認
   - ログを確認してデバッグ