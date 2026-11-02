# pmo-manager

Claude Code のグローバルスラッシュコマンドとして、各プロジェクトに PMO（Project Management Office）管理ディレクトリをセットアップするツールです。

どの既存プロジェクトでも同じ手順で、仕様書・参考資料・AI との相談ログを一元管理できるようにします。

## インストール

新しい環境では、このリポジトリを clone した場所で Claude Code を起動し、「README.md を読んでセットアップ手順を教えて」と頼むと、以下の手順を案内してもらえます。

以下の `/path/to/pmo-manager` は、**clone した場所の絶対パス**に置き換えてください（例：`/Users/<ユーザー名>/dev/pmo-manager`）。

### 1. リポジトリを clone する

```bash
git clone https://github.com/haya256/pmo-manager.git /path/to/pmo-manager
```

### 2. コマンドをシンボリックリンクで配置する

`commands/` 以下のファイルを `~/.claude/commands/` にシンボリックリンクで配置します。

```bash
mkdir -p ~/.claude/commands
ln -s /path/to/pmo-manager/commands/pmo-init.md ~/.claude/commands/pmo-init.md
```

シンボリックリンクなので、あとから `git pull` するだけで最新の内容が反映されます。

### 3. refs 保護フックを登録する（推奨）

`pmo/refs/` の既存ファイルを Claude が書き換えないようにするフックです。

1. `jq` をインストールする（未インストールの場合。Mac なら `brew install jq`）
2. フックに実行権限があることを確認する

   ```bash
   chmod +x /path/to/pmo-manager/hooks/protect-refs.sh
   ```

3. `~/.claude/settings.json` に以下を追加する（既に `hooks` や `PreToolUse` がある場合は、既存の設定を残したまま配列に追記する）。`command` のパスは `~` を使わず絶対パスで書く

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|MultiEdit|Write|NotebookEdit",
        "hooks": [
          { "type": "command", "command": "/path/to/pmo-manager/hooks/protect-refs.sh" }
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

## コマンド

| コマンド | 内容 |
|---|---|
| `/pmo-init` | `pmo/` ディレクトリ・`README.md`・`.gitignore` 追記を一括セットアップ |

## `/pmo-init` の動作

プロジェクトのルートディレクトリで `/pmo-init` を実行すると、以下をセットアップします。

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
```

**`pmo/README.md` の自動生成：**

プロジェクトのコード・README・設定ファイルを読み取り、以下のテンプレートに沿って内容を記入します。

```markdown
# プロジェクト名

## ディレクトリの使い方

## 目的・やりたいこと

## 現在の状況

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
