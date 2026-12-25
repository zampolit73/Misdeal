# Production QA, delivery, reproducibility

## Gate 0 — Identity and provenance

`asset_id`, `source file`, разрешённость прав, spec revision, approved art, engine/platform/target render profile.

## Gate 1 — Structural

Наличие файлов, расширение, размеры, RGBA и метаданные, полный список expected clips/states, уникальность имён, пути без traversal, состав архива. Для 3D: фактическая mesh/rig/skin/clip data, а не по одному имени `.glb`.

## Gate 2 — Technical quality

- 2D: frame bounds, padding, pivot, alpha/halos, order, loop seam, no duplicate frame accidentally presented as movement.
- 3D: topology/normals/UV, weights/extreme poses, bone naming, clip loop, scale/axes, socket transform.
- VFX: warning->impact correspondence, clarity, no accidental alpha darkening, texture sampling and material compatibility.

## Gate 3 — Runtime import

Only `PASS` after actual import + test playback/scene. Generic manifest validity does **not** imply importer compatibility.

## Gate 4 — In-game

Animation transition, hitboxes, root movement, camera/readability, event order, game speed/hitstop, low-spec fallback.

## Gate 5 — Release-oriented

Source licensing and provenance, sizes/texture memory, platform formats, final copy naming, project version and reproducible export workflow.

## Проверка с уровнем доказательства

```text
[PASS] static atlas dimensions: 512x128, checked via Pillow
[PASS] JSON fields validated against atlas bounds
[NOT RUN] 3D import: Blender not available
[NOT RUN] in-game animation playback: engine unavailable
[FAIL] attack active window mismatch; requires design clarification
```

**Не ставь PASS, если команда или проверка реально не запускалась.** В отчёте `templates/QA_REPORT.md` фиксируй инструменты, версию и конкретный наблюдаемый результат.

## Delivery bundle

```text
<asset_id>/
  README.md
  manifest.json
  source/             # только если фактически предоставлены/созданы
  sprites/ or models/ # реальные произведённые файлы
  clips/              # если применимо
  qa/QA_REPORT.md
```

Если у пользователя нет доступа к ZIP/file tool, дай точную структуру и полностью копируемые тексты, не выдумывай ссылки.
