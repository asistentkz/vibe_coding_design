$ErrorActionPreference = 'Stop'

$src = $PSScriptRoot
$dst = Join-Path $env:USERPROFILE '.claude'

Write-Host ''
Write-Host 'Установка конвейера дизайна'
Write-Host "  откуда : $src"
Write-Host "  куда   : $dst"
Write-Host ''

foreach ($d in @('skills', 'agents')) {
    $p = Join-Path $dst $d
    if (-not (Test-Path $p)) { New-Item -ItemType Directory -Force -Path $p | Out-Null }
}

# Скиллы: каждая папка dp-* заменяется целиком, чужие скиллы не трогаются.
foreach ($s in (Get-ChildItem (Join-Path $src 'skills') -Directory)) {
    $target = Join-Path $dst "skills\$($s.Name)"
    if (Test-Path $target) {
        $item = Get-Item $target -Force
        # Ссылка или junction: удалить только саму ссылку, а не то, на что она указывает.
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { $item.Delete() }
        else { Remove-Item $target -Recurse -Force }
    }
    Copy-Item $s.FullName $target -Recurse -Force
    Write-Host "  скилл      $($s.Name)"
}

foreach ($a in (Get-ChildItem (Join-Path $src 'agents') -Filter *.md)) {
    Copy-Item $a.FullName (Join-Path $dst 'agents') -Force
    Write-Host "  агент      $($a.BaseName)"
}

# Общее для всех скиллов — внутрь dp-flow: другие скиллы ищут его по пути ../dp-flow/<папка>.
$flow = Join-Path $dst 'skills\dp-flow'
foreach ($d in @('reference', 'rules', 'templates')) {
    Copy-Item (Join-Path $src $d) (Join-Path $flow $d) -Recurse -Force
    Write-Host "  папка      $d"
}

$need = @(
    'skills\dp-flow\SKILL.md',
    'skills\dp-brief\SKILL.md',
    'skills\dp-spec\SKILL.md',
    'skills\dp-draw\SKILL.md',
    'skills\dp-verify\SKILL.md',
    'skills\dp-handoff\SKILL.md',
    'skills\dp-catalog\SKILL.md',
    'skills\dp-figma\SKILL.md',
    'skills\dp-flow\reference\status-board.md',
    'skills\dp-flow\reference\raskladka.md',
    'skills\dp-flow\reference\priyomka.md',
    'skills\dp-flow\reference\figma-grabli.md',
    'skills\dp-flow\rules\base.md',
    'skills\dp-flow\rules\dashboard.md',
    'skills\dp-flow\rules\admin.md',
    'skills\dp-flow\rules\client-app.md',
    'skills\dp-flow\rules\landing.md',
    'skills\dp-flow\templates\profil.md',
    'skills\dp-flow\templates\maket.html',
    'skills\dp-flow\templates\paket-priyomki.html',
    'skills\dp-flow\templates\docs\00-status.md',
    'skills\dp-flow\templates\docs\10-biznes-tz.md',
    'skills\dp-flow\templates\docs\20-dizayn-tz.md',
    'skills\dp-flow\templates\docs\30-revyu-pokrytiya.md',
    'skills\dp-flow\templates\docs\90-log-novogo.md',
    'agents\dp-verifier.md',
    'agents\dp-scout.md'
)

$miss = @()
foreach ($n in $need) { if (-not (Test-Path (Join-Path $dst $n))) { $miss += $n } }

Write-Host ''
if ($miss.Count -eq 0) {
    Write-Host "Готово. Все $($need.Count) файлов на месте."
    Write-Host 'Запусти claude из папки проекта и набери /dp-flow'
} else {
    Write-Host 'Не хватает файлов:'
    foreach ($m in $miss) { Write-Host "  $m" }
    Write-Host 'Скачай репозиторий заново через git clone и запусти скрипт ещё раз.'
    exit 1
}
Write-Host ''
