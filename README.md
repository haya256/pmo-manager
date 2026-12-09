# pmo-manager

Claude Code のグローバルスラッシュコマンドとして、各プロジェクトに PMO（Project Management Office）管理ディレクトリをセットアップするツールです。

どの既存プロジェクトでも同じ手順で、仕様書・参考資料・AI との相談ログを一元管理できるようにします。

## インストール

新しい環境では、このリポジトリを clone した場所で Claude Code を起動し、「README.md を読んでセットアップ手順を教えて」と頼むと、以下の手順を案内してもらえます。

以下の `/path/to/pmo-manager` は、**clone した場所の絶対パス**に置き換えてください（例：macOS なら `/Users/<ユーザー名>/dev/pmo-manager`、Windows なら `C:/Users/<ユーザー名>/dev/pmo-manager`）。

### 1. リポジトリを clone する

```bash
git clone https://github.com/haya256/pmo-manager.git /path/to/pmo-manager
```

### 2. コマンドを `~/.claude/commands/` に配置する

**macOS / Linux** — シンボリックリンクで配置します。あとから `git pull` するだけで最新の内容が反映されます。

```bash
mkdir -p ~/.claude/commands
ln -s /path/to/pmo-manager/commands/pmo-init.md ~/.claude/commands/pmo-init.md
```

**Windows** — シンボリックリンクの作成には管理者権限または開発者モードが必要で、Git Bash の `ln -s` は空ファイルを作って失敗することがあります（この状態だと `/pmo-init` は登録されるのに何も起きません）。同梱のスクリプトでコピー配置してください。

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

コピー方式なので、`git pull` したあとは `install.ps1` を再実行してください。

### 3. refs 保護フックを登録する（推奨）

`pmo/refs/` の既存ファイルを Claude が書き換えないようにするフックです。Python 3 だけで動きます（`jq` などは不要）。

1. `python3 --version`（Windows は `python --version`）が通ることを確認する
2. `~/.claude/settings.json` に以下を追加する。既に `hooks` や `PreToolUse` がある場合は、既存の設定を残したまま配列に追記する。`command` のパスは `~` を使わず絶対パスで書く

**macOS / Linux**

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|MultiEdit|Write|NotebookEdit",
        "hooks": [
          { "type": "command", "command": "python3 /path/to/pmo-manager/hooks/protect_refs.py" }
        ]
      }
    ]
  }
}
```

**Windows** — パスは `C:/Users/...` のようにスラッシュ区切りで書くと JSON のエスケープが不要です。

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|MultiEdit|Write|NotebookEdit",
        "hooks": [
          { "type": "command", "command": "python C:/Users/<ユーザー名>/dev/pmo-manager/hooks/protect_refs.py" }
        ]
      }
    ]
  }
}
```

- `pmo/refs/` 以下の既存ファイルへの編集・上書きをブロックし、refs 外で作業するよう Claude に伝えます
- 新しいファイルの追加はブロックしません
- Bash 経由の書き換え（`sed -i` など）や手作業での編集は対象外です

### 4. Claude Code を再起動する

新しいセッションで `/pmo-init` が使えれば完了です。

> **補足：** このリポジトリ自身の `pmo/` は `.gitignore` 対象のため、clone しても含まれません。

## アップデート

clone した場所で `git pull` したあと、OS ごとに次を行います。

**macOS / Linux** — シンボリックリンクなので、`git pull` だけで反映されます。

```bash
git pull
```

**Windows** — コピー方式なので、`git pull` のあとに **必ず `install.ps1` を再実行**します。再実行しないと、古いコマンドが残り続けます（気づく手がかりはありません）。

```powershell
git pull
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

どちらの OS でも、`git pull` で `hooks/` に変更が入った場合は、内容に目を通してから使ってください（フックは確認なしで実行されるため）。

> **旧フックからの移行：** `~/.claude/settings.json` に `hooks/protect-refs.sh` を登録している場合、このスクリプトは削除済みなので動きません。`command` を `python3 /path/to/pmo-manager/hooks/protect_refs.py`（Windows は `python C:/.../protect_refs.py`）に書き換えてください。

## コマンド

| コマンド | 内容 |
|---|---|
| `/pmo-init` | `pmo/` ディレクトリ・`README.md`・`CLAUDE.local.md`・`.gitignore` 追記を一括セットアップ（`pmo/` が既にあれば足りないものだけを足す） |

## `/pmo-init` の動作

プロジェクトのルートディレクトリで `/pmo-init` を実行すると、以下をセットアップします。

`pmo/` が既にあるプロジェクトでは、新規セットアップはせず、足りないもの（`CLAUDE.local.md` の更新ルール、`.gitignore` のエントリ、「現在の状況」見出しの日付）だけを足します。既にあるファイルの内容は消しません。

**作成されるディレクトリ：**

```
your-project/
├── config/   # 設定ファイル置き場（.gitignore 対象）
├── data/     # ユーザーデータ置き場（.gitignore 対象）
└── pmo/      # PMO 管理ディレクトリ（.gitignore 対象）
    ├── README.md   # プロジェクトの目的・現状・課題・決定事項
    ├── refs/       # 参考資料置き場（置いたあとは書き換えない）
    │   └── README.md   # refs のルール
    └── log/        # AI とのやりとりメモ・議事録
```

**`.gitignore` への追記：**

```gitignore
# PMO管理ディレクトリ（非公開）
pmo/

# 設定ファイル（非公開）
config/

# ユーザーデータ（非公開）
data/

# 自分専用の Claude への指示（非公開）
CLAUDE.local.md
```

既にあるエントリは追記しません。git リポジトリで `CLAUDE.local.md` が既にコミットされている場合は、その旨を知らせます。

**`CLAUDE.local.md` への PMO 更新ルールの追記：**

プロジェクト直下の `CLAUDE.local.md`（git 管理外・セッション開始時に読み込まれる）に、作業の区切りで `pmo/README.md` の「現在の状況」と「直近の課題」を更新するルールを書きます。コミット・公開されうる `CLAUDE.md` には書きません。

**`pmo/README.md` の自動生成：**

プロジェクトのコード・README・設定ファイルを読み取り、以下のテンプレートに沿って内容を記入します。

```markdown
# プロジェクト名

## ディレクトリの使い方

## 目的・やりたいこと

## 現在の状況（YYYY-MM-DD 時点）

## ファイル構成メモ

## 直近の課題

## 決定事項ログ
```

## 設計方針

- **既存プロジェクトの構成を変えない** — `pmo/`・`config/`・`data/` を追加するだけ
- **`pmo/` は非公開** — 仕様書・AI との相談ログ等、外部に出したくない情報を置く
- **`pmo/refs/` は書き換えない** — 参考にした資料を当時のまま残す場所。更新していくファイルは `pmo/` 直下か refs 以外のディレクトリに置く
- **`config/` は非公開** — API キー・認証情報など、秘密情報を持つ設定ファイルを置く
- **`data/` は非公開** — ユーザーデータや生成物など、リポジトリに含めたくないファイルを置く
- **10MB 以上のファイルは `pmo/` に含めない** 運用を推奨
