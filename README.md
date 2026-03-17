# pmo-manager

Claude Code のグローバルスラッシュコマンドとして、各プロジェクトに PMO（Project Management Office）管理ディレクトリをセットアップするツールです。

どの既存プロジェクトでも同じ手順で、仕様書・参考資料・AI との相談ログを一元管理できるようにします。

## インストール

`commands/` 以下のファイルを `~/.claude/commands/` にシンボリックリンクで配置します。

```bash
ln -s /path/to/pmo-manager/commands/pmo-init.md ~/.claude/commands/pmo-init.md
```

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
    ├── refs/       # 参考資料置き場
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

## 目的・やりたいこと

## 現在の状況

## ファイル構成メモ

## 直近の課題

## 決定事項ログ
```

## 設計方針

- **既存プロジェクトの構成を変えない** — `pmo/`・`config/`・`data/` を追加するだけ
- **`pmo/` は非公開** — 仕様書・AI との相談ログ等、外部に出したくない情報を置く
- **`config/` は非公開** — API キー・認証情報など、秘密情報を持つ設定ファイルを置く
- **`data/` は非公開** — ユーザーデータや生成物など、リポジトリに含めたくないファイルを置く
- **10MB 以上のファイルは `pmo/` に含めない** 運用を推奨
