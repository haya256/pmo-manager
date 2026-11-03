# pmo-manager のコマンドを ~/.claude/commands/ に配置する（Windows 用）。
#
# Windows ではシンボリックリンクの作成に管理者権限または開発者モードが必要なため、
# コピー方式で配置する。`git pull` したあとはこのスクリプトを再実行すること。
#
#   powershell -ExecutionPolicy Bypass -File .\install.ps1

$ErrorActionPreference = 'Stop'

$repo = Split-Path -Parent $MyInvocation.MyCommand.Path
$src = Join-Path $repo 'commands'
$dest = Join-Path $HOME '.claude\commands'

if (-not (Test-Path $src)) {
    throw "commands/ が見つかりません: $src"
}

New-Item -ItemType Directory -Force -Path $dest | Out-Null

$files = Get-ChildItem -Path $src -Filter '*.md' -File
foreach ($f in $files) {
    $target = Join-Path $dest $f.Name
    Copy-Item -Path $f.FullName -Destination $target -Force
    Write-Host "配置しました: $target"
}

$hook = (Join-Path $repo 'hooks\protect_refs.py').Replace([char]92, [char]47)
$q = [char]34

Write-Host ''
Write-Host "コマンドを $($files.Count) 件配置しました。Claude Code を再起動すると /pmo-init が使えます。"
Write-Host ''
Write-Host 'refs 保護フックを有効にするには ~/.claude/settings.json の hooks.PreToolUse に以下を追記してください:'
Write-Host ''
Write-Host '  {'
Write-Host '    "matcher": "Edit|MultiEdit|Write|NotebookEdit",'
Write-Host '    "hooks": ['
Write-Host ('      { ' + $q + 'type' + $q + ': ' + $q + 'command' + $q + ', ' + $q + 'command' + $q + ': ' + $q + 'python ' + $hook + $q + ' }')
Write-Host '    ]'
Write-Host '  }'
