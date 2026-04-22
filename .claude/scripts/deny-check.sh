#!/bin/bash

# JSON 入力を読み取り、コマンドとツール名を抽出
input=$(cat)
command=$(echo "$input" | jq -r '.tool_input.command' 2>/dev/null || echo "")
tool_name=$(echo "$input" | jq -r '.tool_name' 2>/dev/null || echo "")

# Bash コマンドのみをチェック
if [ "$tool_name" != "Bash" ]; then
  exit 0
fi

# プロジェクトルートを検出（.claude ディレクトリがある場所を探す）
find_project_root() {
  local current_dir="$PWD"
  while [ "$current_dir" != "/" ]; do
    if [ -d "$current_dir/.claude" ]; then
      echo "$current_dir"
      return
    fi
    current_dir="$(dirname "$current_dir")"
  done
  # .claudeディレクトリが見つからない場合、プロジェクト名から推測
  local project_name="$(basename "$PWD")"
  echo "/Users/swe-dx-l0004/git/$project_name"
}

project_root="$(find_project_root)"
settings_local_file="$project_root/.claude/settings.local.json"
settings_file="$project_root/.claude/settings.json"

# 両方の設定ファイルから Bash コマンドの拒否パターンを取得
deny_patterns=""
if [ -f "$settings_local_file" ]; then
  local_patterns=$(jq -r '.permissions.deny[] | select(startswith("Bash(")) | gsub("^Bash\\("; "") | gsub("\\)$"; "")' "$settings_local_file" 2>/dev/null)
  deny_patterns="$local_patterns"
fi
if [ -f "$settings_file" ]; then
  global_patterns=$(jq -r '.permissions.deny[] | select(startswith("Bash(")) | gsub("^Bash\\("; "") | gsub("\\)$"; "")' "$settings_file" 2>/dev/null)
  if [ -n "$deny_patterns" ] && [ -n "$global_patterns" ]; then
    deny_patterns="$deny_patterns"$'\n'"$global_patterns"
  elif [ -n "$global_patterns" ]; then
    deny_patterns="$global_patterns"
  fi
fi

# コマンドが拒否パターンにマッチするかチェックする関数
matches_deny_pattern() {
  local cmd="$1"
  local pattern="$2"

  # 先頭・末尾の空白を削除
  cmd="${cmd#"${cmd%%[![:space:]]*}"}" # 先頭の空白を削除
  cmd="${cmd%"${cmd##*[![:space:]]}"}" # 末尾の空白を削除

  # glob パターンマッチング（ワイルドカード対応）
  [[ "$cmd" == $pattern ]]
}

# main/master/developブランチへのpushをブロック
if echo "$command" | grep -qE '^git push'; then
  # "git push origin main" や "git push origin master", "git push origin develop" を検出
  if echo "$command" | grep -qE '\b(main|master|develop)\b'; then
    echo "🚫 DENIED: Direct push to main/master/develop branch is not allowed" >&2
    echo "🚫 Use a feature branch and create a Pull Request instead" >&2
    exit 2
  fi
  # 現在のブランチがmain/master/developの場合、引数なしpushもブロック
  current_branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "")
  if [ "$current_branch" = "main" ] || [ "$current_branch" = "master" ] || [ "$current_branch" = "develop" ]; then
    echo "🚫 DENIED: Cannot push from main/master/develop branch" >&2
    echo "🚫 Switch to a feature branch first: git checkout -b feature/your-feature" >&2
    exit 2
  fi
fi

# まずコマンド全体をチェック
while IFS= read -r pattern; do
  # 空行をスキップ
  [ -z "$pattern" ] && continue

  # コマンド全体がパターンにマッチするかチェック
  if matches_deny_pattern "$command" "$pattern"; then
    echo "🚫 DENIED: Command '$command' matches deny pattern '$pattern'" >&2
    echo "🚫 This command is not allowed by security policy" >&2
    echo "🚫 Check .claude/settings.local.json permissions.deny for details" >&2
    exit 2
  fi
done <<<"$deny_patterns"

# コマンドを論理演算子で分割し、各部分もチェック
# セミコロン、&& と || で分割（パイプ | と単一 & は分割しない）
temp_command="${command//;/$'\n'}"
temp_command="${temp_command//&&/$'\n'}"
temp_command="${temp_command//\|\|/$'\n'}"

IFS=$'\n'
for cmd_part in $temp_command; do
  # 空の部分をスキップ
  [ -z "$(echo "$cmd_part" | tr -d '[:space:]')" ] && continue

  # 各拒否パターンに対してチェック
  while IFS= read -r pattern; do
    # 空行をスキップ
    [ -z "$pattern" ] && continue

    # このコマンド部分がパターンにマッチするかチェック
    if matches_deny_pattern "$cmd_part" "$pattern"; then
      echo "🚫 DENIED: Command part '$cmd_part' matches deny pattern '$pattern'" >&2
      echo "🚫 This command is not allowed by security policy" >&2
      echo "🚫 Check .claude/settings.local.json permissions.deny for details" >&2
      exit 2
    fi
  done <<<"$deny_patterns"
done

# コマンドを許可
exit 0
