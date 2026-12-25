# Evidence, event log contract, reporting limits

## Minimal telemetry JSONL for local tests
Каждая строка — отдельный JSON object со строгими полями `run_id` (непустая строка), `seq` (целое положительное, **монотонно возрастающее в рамках run_id**), `type`.

Required first event: `{"run_id":"run-001","seq":1,"type":"run_started","seed":77}` (seed — целое, допускается 0/отрицательный). Terminal event: `{"run_id":"run-001","seq":3,"type":"run_ended","result":"victory","duration_s":125.5}` (result `victory|defeat|aborted`; duration_s >= 0). Optional `type`: `room_entered`, `reward_selected`, `damage_taken`, `softlock_detected`, `crash_detected`, `test_note`. Дополнительные поля инструментарий не интерпретирует, unknown types разрешены для совместимости.

`qa_probe.py` validates JSONL syntax, field types, event sequence, exact one start/end per run, presence of terminal and nonnegative duration, aggregates run outcomes and counts softlocks/crashes. При ошибках парсинга возвращает `exit 2`; при нарушении порогов quality policy — `exit 1`; при недостаточной выборке для запрошенного порога — `exit 3`; без политики либо при всех пройденных запрошенных порогах — `exit 0`. Это **не является проверкой самого игрового билда**.

## Policy (optional JSON)
`min_runs_for_rate` (positive int), `max_softlocks` (nonnegative int), `max_crashes` (nonnegative int), `min_win_rate` и `max_win_rate` (float от 0 до 1). Rate thresholds оцениваются только при N >= `min_runs_for_rate`, иначе `POLICY_INCOMPLETE`, `exit 3` и предупреждение `INSUFFICIENT_SAMPLE_RATE_NOT_EVALUATED`. Поле `policy_checks` фиксирует PASS/FAIL/NOT RUN отдельно для каждого порога; `policy_status` различает NOT_REQUESTED, NOT_EVALUATED, PASS, FAIL и INCOMPLETE. Если другой порог провален, итог FAIL/exit 1 сохраняется вместе с невыполненной rate-проверкой. Это пример технической policy: конкретные границы win rate должен утвердить геймдизайнер и Producer. Порог win rate без группы игроков/автобота и версии игры не информативен. Пустой dataset — INVALID_INPUT/exit 2. Любая ошибка входного набора запрещает оценку всех порогов: policy_checks помечаются NOT RUN, policy_failures остаётся пустым.

`qa_probe` проверяет целостность *логов*, а не правдивость события. Поддельное событие `run_ended` не подтверждает игровую победу. Сложные логи/обрывки реальных сессий могут нуждаться в явно задокументированной политике partial runs; текущий скрипт относится к **завершённым тестовым прогонам**.

## Privacy
Не отправлять player IDs, email, IP, имена, пути с личными данными, access keys и raw crash dumps в общие отчёты. Используй анонимный run_id, удаляй секреты, помечай если тестовые логи синтетические.

## Изменения CLI 1.2
NaN/Infinity, переполнение float и повтор ключа JSON отклоняются. `--out` не может совпадать с журналом/политикой или ссылаться на тот же файл. Отчёт записывается через временный файл. Обнови CI: exit 3 означает неполную оценку, не успех. Для баланса группируй данные по build/config/difficulty и популяции; агрегатор не проверяет сопоставимость этих групп.
