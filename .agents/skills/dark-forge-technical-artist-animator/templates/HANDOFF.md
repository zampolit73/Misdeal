# DARK FORGE handoff record

```yaml
handoff_id: TA-0001
from_role: dark-forge-technical-artist-animator
to_role: dark-forge-game-developer
asset_id: enemy_ash_warden
spec_revision: r01
engine_profile: Godot 4.x
status: asset_built  # not engine_imported until tested
files:
  - path: assets/processed/ash_warden/atlas.png
    kind: rgba-atlas
  - path: assets/processed/ash_warden/atlas.json
    kind: frame-manifest
states: [idle, attack_heavy, hit, death]
pivot: {x: 0.50, y: 0.90, space: normalized-cell}
import_notes:
  - confirm filter mode/PPU with art bible
  - map attack_heavy events to existing state machine
checks:
  static_structure: NOT_RUN
  visual_playback: NOT_RUN
  engine_import: NOT_RUN
blocking_questions: []
next_owner_action: Import and report exact scene + engine version
```

Не оставляй значения `asset_built` и `checks` как есть в реальной передаче, если файлов пока нет: установи честные статусы. Если нужно согласование дизайна или внешности, поменяй `to_role` и вопрос.
