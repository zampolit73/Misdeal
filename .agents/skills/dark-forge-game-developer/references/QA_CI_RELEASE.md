# QA, CI, performance, releases

## Лестница доказательств (никогда не смешивать)

| Level | Результат | Доказательство |
|---|---|---|
| 0 | SPECIFIED | сценарий/контракт, не код |
| 1 | IMPLEMENTED | созданные исходники/путь/commit |
| 2 | STATIC-VERIFIED | parser/lint/schema checks с результатом |
| 3 | TESTED | реально выполненные unit/integration tests и логи |
| 4 | RUNTIME-VERIFIED | запуск сцены в целевом движке / лог |
| 5 | BUILD-VERIFIED | фактически созданный и smoke-tested executable/web build |
| 6 | PLAYTESTED | человеческое прохождение и обратная связь |

Если движок недоступен, честно оставь уровни 4–6 `NOT RUN`. Создание ZIP с кодом не означает созданного исполняемого билда.

## Smoke checklist для игрового вертикального среза

- Открывается меню, начинается run, controls работают.
- Первый враг появляется и может атаковать, получает урон, умирает.
- Есть игровое поражение, победа/конец сцены, повторный запуск.
- После restart не остается продублированных сигналов, пуль, статусов и listeners.
- Нет softlock при отсутствии наград/выхода; fullscreen/pause корректны в контексте задачи.
- Сейв/загрузка — если входят в MVP; если нет, явно пометь за пределами объёма.
- Звуки/арт/assets соответствуют manifest и лицензиям; отсутствующие ресурсы дают управляемые placeholder/fallback.

## Testing pyramid

- **Unit**: pure combat math, effects, seeded map, deck draw/discard, save schema.
- **Integration**: сцена + input + physics + animation timing + resource references.
- **Smoke**: старт/бой/проигрыш/рестарт на целевой платформе.
- **Property / fuzz**: множество seed, random compositions, boundary values, load corruption.
- **Performance**: frame time/fps и memory на target hardware. Сначала измерить baseline; оптимизировать hotspots.

## CI минимальный состав

1. Checkout по конкретному commit.
2. Проверка зависимостей/лицензий и asset manifests.
3. Engine-specific static check (только если engine environment присутствует).
4. Автотесты (действительно поддерживаемые проектом).
5. Export/build (если SDK/export templates готовы).
6. Артефакты: binary, logs, checksums, known issues; секреты — из секрет-хранилища CI.

Не добавляй в ответ несуществующую CI-конфигурацию или фиктивные success logs.

## Bug report

```
ID / Severity: P0 crash | P1 broken feature | P2 visual/UX | P3 polish
Expected:
Actual:
Build / engine version / platform:
Seed / scene / save:
Steps to reproduce:
Logs/screenshot:
Suspected cause (hypothesis vs confirmed):
Fix and regression test:
Status: OPEN / FIXED-UNVERIFIED / VERIFIED
```

## Release

Укажи платформу/архитектуру, controls, supported GPU/OS (если реально проверено), current known issues, redistribution licenses, third-party assets/fonts/audio, privacy if collecting telemetry, версии контента/save compatibility. Не утверждай публикацию в Steam/Epic/магазинах без подтверждения действия.
