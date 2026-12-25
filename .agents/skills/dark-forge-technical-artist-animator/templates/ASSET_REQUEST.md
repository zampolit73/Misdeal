# Asset request / производственное ТЗ

| Поле | Значение |
|---|---|
| `asset_id` | `enemy_ash_warden` |
| `request_revision` | `r01` |
| `requester` | `dark-forge-game-developer` |
| `design_owner` | `dark-fantasy-roguelike-designer` |
| `art_owner` | `dark-fantasy-game-artist` |
| `pipeline_owner` | `dark-forge-technical-artist-animator` |
| Purpose | Enemy actor for vertical slice |
| Approved concept | Path/ref or `MISSING` |
| Engine + version | `Godot 4.x (verify project)` |
| Platform | PC, 2D top-down |
| Camera / orientation | 3/4 top down, one facing direction (example) |
| Game scale | 64 px character reference, 16/32 px tiles (illustrative) |
| Style | See approved art bible |
| States | `idle,move,attack_heavy,hit,death` |
| Key events | `telegraph_start`, `active_start/end`, `impact_vfx`, `death_done` |
| Source needs | Layered concept or actual frame sequence |
| Format | RGBA PNG + atlas JSON / GLB as required |
| Pivot/socket | Feet bottom-center / `socket_weapon_r` |
| Alpha / color space | straight alpha / sRGB for artwork (verify engine import) |
| Budgets | Explicit project-dependent thresholds or `TBD` |
| Validation required | Static + visual playback + engine import |
| Approval | Art / Gameplay / Tech / User |

**Пример — заменить реальными параметрами проекта.** Отсутствующие значения не выдумывай; используй `TBD` с ответственным владельцем.
