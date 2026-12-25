# Engine integration profiles (confirm project versions first)

Эти разделы — рекомендации по workflow, **не обещание**, что конкретный импортёр/апи поддерживается всеми версиями. Перед записью engine-specific скриптов прочитай файлы проекта/версию, а при необходимости документацию.

## Godot 4.x

**2D:** PNG atlas / spritesheet, `Sprite2D`, `AnimatedSprite2D + SpriteFrames`, либо `AnimationPlayer`/`AnimationTree` для сложных переходов. Настроить source region/cell size, texture filtering (nearest для строго pixel art), origin, visible scale и repeat для тайлов. Привязать игровые callback/signal к именованным состояниям без дублирования gameplay authority. Не утверждать, что generic JSON атлас напрямую импортируется в SpriteFrames: при необходимости создать скрипт-конвертер или указать ручные шаги.

**3D:** импорт glTF/GLB, скелет/AnimationLibrary/AnimationPlayer в зависимости от структуры. Проверить root transform и orientation, color space/normal maps/material channels. Сформировать тестовую сцену: скелет, root, clip playback, attachments. Shader language Godot отличается от HLSL и Shader Graph.

## Unity (проверить установленную версию/2D packages)

**2D:** Texture Importer `Sprite (2D and UI)`, `Multiple` и Sprite Editor/slice при необходимости; filter mode Point для pixel-art при соответствующем art bible, PPU и pivot. Clip assets, Animator Controller/StateMachine, Animation Events, привязка transforms и clips. JSON атлас из этой папки — документация раскладки, **не готовый стандартный Unity Spritesheet importer**; нужен конвертер при автоматизации.

**3D:** Avatar configuration, rig type (Generic/Humanoid) согласно модели, bone mapping, clip splits, root motion policy; проверить imported normals/tangents/scale, materials, animations, prefab.

## Unreal Engine 5.x (проверить конкретную версию и доступные плагины)

**3D:** Skeletal Mesh, Skeleton, Animation Sequences, Animation Blueprint/State Machine, sockets, montages/notifies и root motion, если предусмотрено. Пайплайн glTF/FBX зависит от версии и компонентов. Не считать blender `glb` и engine `uasset` взаимозаменяемыми.

**2D:** Paper2D/sprites/flipbooks (если плагин и pipeline доступны), либо UI/plane/material подходы. Не утверждать, что Paper2D включён по умолчанию.

## Общие smoke tests

1. Origin/scale/pivot: камера показывает объект в задуманном положении.
2. State IDs: clips всех required states найдены, не происходит ошибочной циклизации death.
3. Attachment: оружие/эффект не «отлетает» при повороте.
4. Timing: первый телеграф и active frames соответствуют design spec.
5. Visual: alpha edges, filtering, shadows and blend не повреждены.
6. Runtime: на целевой платформе fps/memory/overdraw соответствуют **согласованным** бюджетам.
