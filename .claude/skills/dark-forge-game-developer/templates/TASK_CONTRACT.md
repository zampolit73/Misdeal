# TASK CONTRACT (передача между AI-ролями)

```yaml
task_id: DF-001
from_role: Game Designer
to_role: Game Developer
project_id: unnamed_indie_game
source_revision: GDD-v0.1
task_status: todo
objective: "Реализовать одну играбельную комнату с боем"
engine: "Godot 4.x — версия уточняется по проекту"
platform: PC
scope:
  must_have:
    - "управление персонажем"
    - "один враг с телеграфом и атакой"
    - "урон, смерть и перезапуск"
  not_now:
    - "полный лор"
    - "сетевая игра"
inputs:
  gdd: "ссылка/путь или в текущем сообщении"
  art_manifest: "путь или placeholders"
deliverables:
  - "исходники проекта"
  - "README запуска"
  - "отчёт тестов"
acceptance_criteria:
  - "игрок двигается и атакует"
  - "враг может нанести урон, есть контригра"
  - "после смерти возможен повторный запуск"
risks:
  - "движок может быть недоступен для реального запуска"
next_action: "Проверить входы и среду"
verification: "NOT RUN до появления проекта/движка"
```

YAML выше — **пример данных**, не API или автоматическое межчатовое сообщение.
