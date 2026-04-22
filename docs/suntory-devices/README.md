# S端末向け設定ガイド

このディレクトリには、Suntory標準端末（以下「S端末」）でClaude Code/Codex CLIを利用する際の設定情報を格納しています。

## プロキシ設定（SKYYから利用する方向け）

S端末からのCLI通信は、デフォルト状態ではsgnのProxyサーバーを経由しないため、通信エラーが発生します。

したがってSKYYから利用される方は以下のコマンドをPowerShellで実行し、明示的にプロキシサーバーを指定してください。

**PowerShell:**
```powershell
[Environment]::SetEnvironmentVariable(
  "https_proxy",
  "http://jejp1prfp001.sgn.suntory.co.jp:9400/",
  "User"
)

[Environment]::SetEnvironmentVariable(
  "http_proxy",
  "http://jejp1prfp001.sgn.suntory.co.jp:9400/",
  "User"
)
```

**注意:**
- この設定は永続的に保存されます（PC再起動後も有効）
- 設定反映には新しいターミナルを開く必要があります

## 関連ドキュメント

- [Claude Code導入手順](../claude-code/README.md)
- [Codex CLI ガイド](../codex-cli/README.md)

## 問い合わせ先

不明点や問題が発生した場合は、[#prj-ai-driven-support](https://suntory-wellness.slack.com/archives/C0996GJ00Q6) にて @ai-drive-support 宛へ問い合わせを行ってください。
