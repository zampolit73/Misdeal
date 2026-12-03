# Relic expansion V1 — 3 декабря 2026

25 total relics; 13 original IDs/effects/art unchanged. Twelve additional IDs, with six role-specific and six party-wide effects. The original C art standard is preserved.

![Runtime cutout catalog](cutout_catalog.webp)

| ID | Название | Класс | Правило |
|---|---|---|---|
| `vanguard_spurs` | ШПОРЫ АВАНГАРДА | knight | Рыцарь движется на 18% быстрее в приказе «Натиск». |
| `executioner_blade` | КЛИНОК ПАЛАЧА | knight | Рыцарь наносит на 18% больше урона целям с 35% здоровья или меньше. |
| `watchful_eye` | ГЛАЗ ДОЗОРНОГО | ranger | Следопыт наносит на 12% больше урона с дистанции от 160 ед. |
| `hunter_charm` | ОХОТНИЧИЙ ОБЕРЕГ | ranger | Следопыт наносит на 15% больше урона стражам склепа и боссам. |
| `eclipse_shard` | ОСКОЛОК ЗАТМЕНИЯ | mage | Маг наносит на 16% больше урона, если во взрыве только одна цель. |
| `ash_chalice` | ЧАША ПЕПЛА | mage | После личного убийства следующий удар мага получает +24 к радиусу взрыва. Не накапливается. |
| `hermit_medallion` | МЕДАЛЬОН ОТШЕЛЬНИКА | * | Пока герой путешествует один, его урон увеличен на 12%. |
| `usurer_key` | КЛЮЧ РОСТОВЩИКА | * | У торговца реликвии стоят на 20% дешевле. Не снижает свою цену. |
| `cursed_hourglass` | ЧАСЫ ПРОКЛЯТЫХ | * | Герои наносят на 10% больше урона в первые 6 секунд каждой волны. |
| `iron_rosary` | ЖЕЛЕЗНЫЕ ЧЁТКИ | * | Первый полученный удар в волне слабее на 20%, если у героя не менее 90% здоровья. |
| `pilgrim_flask` | ФЛЯГА ПАЛОМНИКА | * | Отдых в лагере восстанавливает дополнительно 10% максимального здоровья. |
| `oath_banner` | ОБЛОМОК ЗНАМЕНИ | * | Герой наносит на 8% больше урона, если рядом (до 140 ед.) живой союзный герой. |

## Правила получения и переноса

Existing Act I relic sources use the expanded eligible pool. Role filters and non-duplication remain. Hermit: solo only, banner: duo/trio only on acquisition; key unavailable after VIII; flask unavailable from XII onward. A relic already held remains held. Keep locked stock stable in saves. Key discounts only merchant relics after Oath adjustment, rounded up; own purchase full price; sold UI shows purchased without recomputing historical price. Rest bonus adds 10 percentage points before cap; no shop healing discount. Act II imports existing relics and combat effects, no new dedicated Act II drop sources or rarity. No increased offer or drop counts. Original achievement all_relics still requires the original 13 IDs; old unlock retained.

## Проверка

- Godot 4.7.2 headless import and full GUT 443/443 (101319 assertions) before final merchant-display / F6 fixture follow-up. Final affected suites: 62/62 final targeted (2999 assertions).
- Act II campaign handoff smoke 715/715, seven rosters, actual inherited stats and effects.
- Asset dimensions, transparency, unique hash, all 25 catalog entries, read-only page selection; all 12 rules and old interactions tested.
- Native framebuffer blocked: no X11 or Wayland display in this execution environment. Catalog is actual runtime cutouts on a neutral swatch, not screenshot. CI/player visual and gameplay balance acceptance pending.
- F6 → Интерфейс → Архив · все 25 реликвий (QA). Start on page 2; arrows/PageUp/PageDown, F11 hides QA toolbar; verify the empty 13th niche, unknown entries on real archive, actual merchant price labels, tooltip and item scale. QA sandbox only; not a player collection unlock.
- Native opt-in matrix: archive_reliquary_full,archive_reliquary_page2,camp_merchant_relics.

All percentages and thresholds are initial balance hypotheses; tune only after real runs. No rarity introduced.

DEV license check: all registry hashes checked, delta against previous main 18/18 new resources registered, 717 registered paths, 0 errors, 8 pre-existing legacy warnings. Shallow checkout does not prove historical ancestry; the prior full-history audit remains recorded in Relic Art V2.
