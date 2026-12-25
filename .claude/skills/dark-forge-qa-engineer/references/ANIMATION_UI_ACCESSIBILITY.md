# 2D/3D/animation/VFX/UI testing

## Handoff inputs
`asset_id`, `spec_revision`, `style bible`, atlas/sprite/mesh path, `state_id`, orientation, units/PPU, pixel grid, skeleton/clip list, event mapping, timebase in seconds, FPS, origin/pivot, import profile, target platform and quality tier.

## 2D / Pixel
Check expected frames vs actual file count; empty/duplicate frame suspicion; logical bounding boxes and pivot across frames; transparency edges/bleed at mip levels; nearest filtering for deliberate pixel-perfect styles; no UV bleed from atlas; direction/side flipping consistent with design. Сравни `attack_active_s` из GDD с игровыми событиями, не оценивай окно атаки по кадру на глаз.

## 3D
Scale and handedness, root motion, mesh bounds, skeleton hierarchy, retargeted poses, foot sliding, clipping of weapons/cloth, vertex normal errors, lightmap/PBR map channels, collision proxies, LOD transition pops. Визуальный осмотр в DCC не равен import/runtime тесту.

## UI / accessibility
- Критические цифры, контраст и hit/cursor indicators видны в **реальном** размере и низком разрешении, в dark scenes и при VFX spam.
- Доступны состояния hover/focus/disabled/error; если заявлена поддержка геймпада — весь критичный flow проходим им.
- Возможность различить риск/тип урона не только цветом; текст в карточке влезает при локализации; UI overlays не перекрывают выбор.
- Flashing warning, photosensitivity: избегать интенсивных мерцаний; проверка — на заявленных settings. Не выдавать формальное соответствие accessibility standard без полной проверки критериев.

## Тесты
Snapshot/reference-image могут обнаруживать регрессии, но требуют разрешений и tolerances; animations проверяются реальным playback в runtime с тем же FPS/game speed, на котором игра поставляется. Все внешние (неполные) тесты маркировать `NOT RUN`.
