#!/usr/bin/env python3
"""PreToolUse hook: pmo/refs/ 以下の既存ファイルの書き換えをブロックする。

refs は「参考にした資料」をそのまま保管する場所なので、置いたあとは書き換えない。
新規ファイルの追加（Write で存在しないパス）は許可する。

jq などの外部コマンドに依存せず、macOS / Linux / Windows で同じように動く。
"""

import json
import os
import sys

for stream in (sys.stdin, sys.stderr):
    try:
        stream.reconfigure(encoding="utf-8")
    except (AttributeError, ValueError):
        pass

ALLOW = 0
BLOCK = 2

try:
    payload = json.load(sys.stdin)
except (ValueError, UnicodeDecodeError):
    sys.exit(ALLOW)

if not isinstance(payload, dict):
    sys.exit(ALLOW)

tool = payload.get("tool_name") or ""
tool_input = payload.get("tool_input")
if not isinstance(tool_input, dict):
    sys.exit(ALLOW)

path = tool_input.get("file_path") or tool_input.get("notebook_path") or ""
if not isinstance(path, str) or not path:
    sys.exit(ALLOW)

normalized = path.replace("\\", "/")
if "/pmo/refs/" not in normalized and not normalized.startswith("pmo/refs/"):
    sys.exit(ALLOW)

if tool == "Write":
    if not os.path.exists(path):
        sys.exit(ALLOW)
elif tool not in ("Edit", "MultiEdit", "NotebookEdit"):
    sys.exit(ALLOW)

sys.stderr.write(
    "pmo/refs/ は参考資料の保管場所なので、既存ファイル（{path}）は書き換えられません。\n"
    "更新していく内容は pmo/ 直下か、pmo/ 以下の refs 以外のディレクトリに置いてください。\n"
    "refs の資料をもとに作業したい場合は、refs 外にコピーしてから編集してください。\n".format(path=path)
)
sys.exit(BLOCK)
