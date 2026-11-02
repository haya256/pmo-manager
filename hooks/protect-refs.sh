#!/bin/bash
# PreToolUse hook: pmo/refs/ 以下の既存ファイルの書き換えをブロックする。
# refs は「参考にした資料」をそのまま保管する場所なので、置いたあとは書き換えない。
# 新規ファイルの追加（Write で存在しないパス）は許可する。

input=$(cat)
tool=$(printf '%s' "$input" | jq -r '.tool_name // empty')
path=$(printf '%s' "$input" | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty')

case "$path" in
  */pmo/refs/*|pmo/refs/*) ;;
  *) exit 0 ;;
esac

case "$tool" in
  Write)
    [ -e "$path" ] || exit 0
    ;;
  Edit|MultiEdit|NotebookEdit) ;;
  *) exit 0 ;;
esac

cat >&2 <<EOF
pmo/refs/ は参考資料の保管場所なので、既存ファイル（${path}）は書き換えられません。
更新していく内容は pmo/ 直下か、pmo/ 以下の refs 以外のディレクトリに置いてください。
refs の資料をもとに作業したい場合は、refs 外にコピーしてから編集してください。
EOF
exit 2
