# VFX, shaders, visual feedback

## Gameplay-first

Опиши `cause → warning → impact → lingering effect → cleanup`. Для боевых VFX различай ally/enemy, beneficial/danger, physical/magic, interactable/decoration. Dark-fantasy палитра не должна скрывать вражеский AoE. Цвет не может быть единственным критическим индикатором для дальтонизма: добавь форму, контур, паттерн, движение или звук.

## 2D effects

Frame sequences, simple shader flashes, trails, hit sparks, dust, environmental accents. Задай emitter/pivot, world vs screen space, layer/sort, blend mode, life time, fixed vs randomized parameters. Отдельный seeded gameplay RNG независим от random для VFX.

## 3D effects

Particle Systems/Niagara/VFX Graph или engine-native; проверить shader cost, additive overdraw, depth testing, alpha sort, light injection, collisions, GPU/CPU pathways. Если renderer/platform не поддерживает эффект, предложи fallback для low spec.

## Shader authoring

- Зафиксируй движок, render pipeline, shader version и целевую платформу.
- Не выдавай HLSL/GLSL/Godot shader за взаимозаменяемый код.
- Объясняй parameters, naming, references to textures, blending/depth states.
- Не ставь математику шейдера выше игровой читаемости; профилируй реальную сцену.

## Budgets & LOD

Бюджеты выбирать по target device+frame-time, размерам экранных эффектов и интенсивности сцены. Мониторить overdraw, transparency, count of materials/texture sets, batch breaks, memory spikes, animation evaluations and GPU particles. Если profiler не запускался — писать `estimated risk`, не `measured FPS`.

## Example VFX spec

```text
vfx_id: enemy_ash_warden_windup
trigger: attack_heavy startup at 0.1 s
visual: pale cold ring + rising embers, readable against dark floor
duration: 0.35 s
follow_target: root/socket_weapon_r
render_order: behind silhouette, above floor
fallback: 2D ring sprite + limited particles
owner: Technical Artist
QA: does not hide windup pose; read at 100% camera zoom
```
