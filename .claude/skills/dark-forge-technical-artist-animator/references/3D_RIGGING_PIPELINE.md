# 3D, skeleton, skinning, retargeting

## Отличай четыре уровня готовности

1. `visual_reference`: изображения; **mesh отсутствует**.
2. `mesh_only`: geometry, normals, UV, materials; **rig отсутствует**.
3. `rigged`: mesh + skeleton + skin weights, проверены деформации.
4. `animated`: rigged + tested clips + correct root/pivot/events.

## Source + calibration

Определи единицы, упорядочение осей в DCC, target engine basis, skeletal reference pose (A/T), scale 1x внутри runtime, root bone/armature conventions. Проверяй реальную работу transform после импорта, не надейся на exporter defaults. Входные файлы — только с правами на использование.

## Geometry and weights

- Стабильный silhouette, правильные normals, shape topology вокруг суставов и деформируемых частей.
- UV без случайных дыр/overlap, если запекание/texture atlas предполагает non-overlapping UV.
- Skin: все меши привязаны нужным bones; отсутствуют stray influences и необработанные vertices.
- Контроль тестовых поз: наклон и поворот корпуса, сгиб коленей и локтей, большой swing оружием, критические экстремальные позы.
- При retargeting задавай mapping bones, bind/rest pose, scale, IK policy; автоматическое retargeting не гарантирует аккуратную анимацию.
- Attachment points: `socket_weapon_r`, `socket_shield_l`, `socket_vfx_chest`, если они действительно предусмотрены engine integration.

## Clips and root motion

Каждый clip включает `name`, `length_seconds`, `loop`, `root_motion` (`none/in_place/authored`), `start/end pose`, `event frames/time`, authoring fps. Движение при ускорении и перемещении не должно двоиться: или authoritative code-driven locomotion (обычно инди baseline), или согласованная root-motion схема.

## Экспорт

- Для переносимых PBR-моделей с анимацией часто подходит `.glb/.gltf`, но поддержка skeleton/clip/material specifics зависит от версии и импортера; проверяй на реальном проекте.
- `.fbx` нередко применяется для Unreal/Unity и отдельных DCC процессов; изучай версии exporter/importer и axis presets. Не заявляй стабильность без импорта.
- `.obj` обычно переносит меши без skeletal clips; не предлагай его для готовых character rigs.
- `.blend` полезен как исходник, но движок может требовать отдельный экспорт; не считай blend файлом движка.
- Текстуры/материалы/клипы могут требовать отдельных файлов; перечисляй фактические зависимости.

## QA checklist

- Проверены unit/axes/orientation/scale и положение origin.
- Нормали/UV/weights разумны и сохраняются после экспорта.
- `idle`, `locomotion`, `attack`, `hit`, `death`: clip names/lengths exactly match contract.
- Нет foot sliding, wrist twist, skirt clipping, mesh explosion/skin stretching на extreme poses.
- В движке: импортер распознал skeleton, materials, animated mesh, attachments и root policy.

**Если нет Blender/другого DCC:** можно выдать Blender Python script, rig mapping, схемы и checklist. Результат называть **скриптом для создания**, не созданной и проверенной GLB-моделью.
