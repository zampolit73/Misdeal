# Asset pipeline: game artist → technical artist → runtime

## Стандартизованный технический бриф

Каждому ассету назначь:

```
asset_id: enemy_hollow_knight_01
owner: Art Director
status: concept | approved | production | validated | integrated
usage: enemy / idle + attack + hit + death
view: top-down 3/4
source: approved concept reference
output: PNG RGBA spritesheet
frame_size: 96x96 px
animations: idle(6), attack(8), hit(3), death(8)
frame_rate: per-clip in animation metadata
pivot: bottom-center (x=0.5, y=0.9 normalized)
color_space: sRGB
filter: nearest (for pixel art only)
collision: separate runtime shapes; not derived automatically
naming: enemy_hollow_knight_01_<clip>_<index>.png
```

**Все числа — пример контракта, не universal standard.** Фактическое число кадров/размеры/стиль утверждаются GDD и требованиями проекта. Не изменяй утверждённые художником дизайн и пропорции без заявки на правку.

## 2D / Pixel art

- Проверить реальный PNG RGBA, разрешение каждого кадра, одинаковый canvas, отсутствующий alpha bleed, прозрачность, правильный crop/padding.
- Filter `nearest` для пиксель-арта; не смешивать PPU внутри одной анимации. При импорте атласов предотвратить bleeding/texture edge artifacts.
- Pivot/точка опоры, направления, FPS, анимационные события и тайминги атаки должны быть зафиксированы.
- Layer ordering, камера/scale, tile seams/terrain transitions, UI safe areas.
- «Сгенерированный спрайт-лист» не считать валидным пока кадры не проверены на уникальность и одинаковый размер.

## 3D

- Правильные единицы, масштаб, оси, pivot, mesh topology, UV и материал slot mapping.
- Реальный asset format: `.glb/.gltf/.fbx/.blend` только при физическом существовании 3D файлов; `.png` render — concept, не 3D модель.
- Animation names, skeleton bone naming, root motion/retarget rules, loop flags, hit event frame markers.
- Materials: BaseColor/Normal/Roughness/Metallic/AO (если нуждаются); texture resolution budget и compression.
- LOD/collision, draw calls и memory budget — по целевой платформе после профилирования, не произвольные «жёсткие» числа.

## UI/UX integration

- Хранить локализуемые тексты в UI layer, не запекать цифры и перевод в изображение.
- Учитывать safe zones, scaler, gamepad focus, hover/focus/disabled states, доступную читаемость.
- Разделить художественные assets карточек и runtime отображение стоимости/эффектов.

## Manifest и приёмка

В манифесте: `asset_id`, relative file path, format, dimensions/triangles/materials по типу, import settings, animations, pivot, license/source, owner, revision, checksums при необходимости, state. Для интеграции нужны **проверка файлов + import в целевой движок + preview/gameplay проверка**; любой непройденный этап — пометить.

## Когда требовать художественную переработку

Проблемы силуэта, нечитаемая телеграфируемая атака, неконсистентная палитра, слишком темный фон, несовпадение перспективы — issue для Art Director с скрином, игровой шкалой, воспроизводимым примером и конкретным критерием приёмки. Не отвечай техническим «магическим» фильтром на структурную проблему исходного арта.
