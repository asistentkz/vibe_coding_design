#!/usr/bin/env bash
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)"
dst="$HOME/.claude"

echo
echo "Установка конвейера дизайна"
echo "  откуда : $src"
echo "  куда   : $dst"
echo

mkdir -p "$dst/skills" "$dst/agents"

# Скиллы: каждая папка dp-* заменяется целиком, чужие скиллы не трогаются.
for s in "$src"/skills/*/; do
  name="$(basename "$s")"
  # Ссылка: удалить только саму ссылку, а не то, на что она указывает.
  if [ -L "$dst/skills/$name" ]; then rm -f "$dst/skills/$name"; else rm -rf "$dst/skills/$name"; fi
  cp -R "$s" "$dst/skills/$name"
  echo "  скилл      $name"
done

for a in "$src"/agents/*.md; do
  cp "$a" "$dst/agents/"
  echo "  агент      $(basename "$a" .md)"
done

# Общее для всех скиллов — внутрь dp-flow: другие скиллы ищут его по пути ../dp-flow/<папка>.
for d in reference rules templates; do
  cp -R "$src/$d" "$dst/skills/dp-flow/$d"
  echo "  папка      $d"
done

need=(
  skills/dp-flow/SKILL.md
  skills/dp-brief/SKILL.md
  skills/dp-spec/SKILL.md
  skills/dp-draw/SKILL.md
  skills/dp-verify/SKILL.md
  skills/dp-handoff/SKILL.md
  skills/dp-catalog/SKILL.md
  skills/dp-figma/SKILL.md
  skills/dp-flow/reference/status-board.md
  skills/dp-flow/reference/raskladka.md
  skills/dp-flow/reference/priyomka.md
  skills/dp-flow/reference/figma-grabli.md
  skills/dp-flow/rules/base.md
  skills/dp-flow/rules/dashboard.md
  skills/dp-flow/rules/admin.md
  skills/dp-flow/rules/client-app.md
  skills/dp-flow/rules/landing.md
  skills/dp-flow/templates/profil.md
  skills/dp-flow/templates/maket.html
  skills/dp-flow/templates/paket-priyomki.html
  skills/dp-flow/templates/docs/00-status.md
  skills/dp-flow/templates/docs/10-biznes-tz.md
  skills/dp-flow/templates/docs/20-dizayn-tz.md
  skills/dp-flow/templates/docs/30-revyu-pokrytiya.md
  skills/dp-flow/templates/docs/90-log-novogo.md
  agents/dp-verifier.md
  agents/dp-scout.md
)

miss=()
for n in "${need[@]}"; do
  [ -s "$dst/$n" ] || miss+=("$n")
done

echo
if [ ${#miss[@]} -eq 0 ]; then
  echo "Готово. Все ${#need[@]} файлов на месте."
  echo "Запусти claude из папки проекта и набери /dp-flow"
else
  echo "Не хватает файлов:"
  printf '  %s\n' "${miss[@]}"
  echo "Скачай репозиторий заново через git clone и запусти скрипт ещё раз."
  exit 1
fi
echo
