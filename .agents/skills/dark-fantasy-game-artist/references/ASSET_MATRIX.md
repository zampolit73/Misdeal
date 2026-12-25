# ASSET MATRIX — ЧТО СОЗДАВАТЬ И ПРОВЕРЯТЬ

Параметры ниже — предложенные отправные значения, их нужно переопределять под ТЗ проекта.

| Тип | Цель | Параметры по умолчанию для прототипа | QA перед использованием |
| --- | --- | --- | --- |
| Pixel hero/enemy | игра, top-down / side | 48×48 или 64×64, PNG RGBA | silhouette, alpha, grid, anchor |
| Pixel boss | крупный противник | 96×96 или 128×128, PNG RGBA | scale относительно героя, hit area |
| Sprite animation | idle, walk, attack, death | одинаковый canvas, PNG frames + optional atlas | реальные разные кадры, anchor, timing |
| Pixel tileset | level art | 16/32/48/64 grid, PNG | seams, edges, corners, modularity |
| 2D character | character / enemy concept | long side 1024–2048, PNG | anatomy, distinct silhouette |
| Card illustration | portrait/card frame | 3:4 или под макет, PNG | safe area под UI, focal point |
| Inventory icons | items / spells | 64–256 source → downscale | читаемость в 32 px, единый light |
| Battle VFX | spell / attack | PNG sequence / flipbook | alpha, motion, fps, overdraw |
| Parallax environment | levels | широкие отдельные слои PNG | seamless edges и scale movement |
| Iso asset | карта / town / roguelike | единая iso camera + target tile | единый свет, ориентация, edge-fit |
| 3D concept | reference sheet | front/side/back + 3/4 PNG | непротиворечивость ракурсов |
| 3D model | движок | GLB/FBX/BLEND **только если создан** | mesh, UV, scale, pivot, materials |
| PBR texture | 3D shaders | BaseColor, Normal, Roughness etc. | real usable maps; encoding/channel checks |
| Logo/rune/UI glyph | система интерфейса | SVG/PNG при создании | читабельность, оригинальность |
| Key art/splash | store / promo | крупная композиция, под платформу | crop zones, mood, product identity |
| Monster bestiary | lore/worldbuilding | consistent illustrated plates | фракции, scale reference, variation |

## Пример состава выпуска «один герой»

`concept/hero_turnaround.png`, `sprites/hero_idle_000.png` ... , `sprites/hero_attack_000.png` ..., `atlas/hero_idle.png`, `atlas/hero_idle.json`, `docs/hero_manifest.json`. Создавай только те файлы, на которые действительно хватает исходных изображений и инструментов.

## Пример manifest

```json
{
  "project": "example_dark_roguelike",
  "asset_id": "char_ashen_knight",
  "status": "prototype",
  "category": "character_sprite",
  "style": "pixel_gothic",
  "camera": "top_down_3_4",
  "native_resolution": [64, 64],
  "transparent": true,
  "pivot_normalized": [0.5, 0.92],
  "animations": {"idle": {"frames": 6, "fps": 8}},
  "engine": "Godot",
  "notes": "Example only; update to real exported files"
}
```
