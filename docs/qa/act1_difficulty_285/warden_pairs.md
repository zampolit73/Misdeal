# Костяной Страж XIII · смена плана после поражения

21 декабря 2026. Разбор [записанных прогонов](README.md) на 438bf44. Исходные CSV проверены по Git на f76b2336. Это повторный анализ данных, без новых запусков движка.

**Для следующего плейтеста** проверить, замечает ли игрок возможность пересмотреть приказы после оплаты «Последней сделки». Не назначать «Прикрытие → охота» автоматически. В четырёх из шести повторных боёв троек смена на этот план не спасла отряд.

| Группа | Первая попытка, все выходы к XIII | Повтор с «Общим натиском» | «Охота на поддержку» | «Прикрытие → охота» |
|---|---:|---:|---:|---:|
| Все | 19/31 | 0/8 | 0/8 | 3/8 |
| Маг как главный герой | 4/10 | 0/3 | 0/3 | 2/3 |
| Три героя | 4/12 | 0/6 | 0/6 | 2/6 |
| Три героя с двумя шрамами | 2/8 | 0/4 | 0/4 | 1/4 |

Сравнивать между собой можно три правых столбца. Из 12 поражений девять имели подтверждённую пару для «Охоты на поддержку», восемь для обоих планов. Использованы только строки matched=1 из [rematches.csv](rematches.csv) с проверенным в исходном прогоне совпадением состояний до поражения и после оплаты. Сами снимки в CSV отсутствуют. Несовпадения исключены, даже если совпала последовательность карт.

| Главный герой | Seed | Маршрут | Шрамы | Джек в исходном повторе | Итог «Прикрытие → охота» |
|---|---:|---|---|---|---|
| Рыцарь | 29002 | risk | 0 | нет | Победа |
| Рыцарь | 29003 | recruit | 2 | нет | Поражение |
| Рыцарь | 29005 | baseline | 0 | нет | Поражение |
| Маг | 29003 | baseline | 1 | нет | Победа |
| Маг | 29003 | recruit | 2 | да | Поражение |
| Маг | 29005 | recruit | 2 | да | Победа |
| Следопыт | 29003 | recruit | 2 | нет | Поражение |
| Следопыт | 29005 | recruit | 1 | нет | Поражение |

Обе победы троек принадлежат Магу. Третья победа получена Рыцарем в одиночку. Группы пересекаются. У Мага на 29003 между маршрутами различаются Джек, здоровье, шрамы и артефакты. Приписать разницу одному шраму нельзя. На 29005 у Мага baseline и recruit совпадают по картам, но только recruit прошёл проверку пары. Восемь разных маршрутов используют всего три seed. Данных недостаточно для оценки вероятности победы игрока или отдельного влияния случайности.

## Самопроверка

Запустить Python 3 из каталога этого отчёта. Проверка связывает четыре таблицы по герою, seed и маршруту. Отдельно сверяет исходы повторов с журналом боёв.

```python
import csv
def rows(file):
    with open(file+'.csv', encoding='utf8', newline='') as f:
        return list(csv.DictReader(f))
def key(r):
    return r['role'],r['seed'],r['route']
def index(records):
    result = {key(r):r for r in records}
    assert len(result)==len(records)
    return result
boss=index(rows('boss'))
retry=index([r for r in rows('battles') if r['plan']=='assault'
             and r['retry']=='1' and r['encounter']=='bone_warden'])
assert set(retry)=={k for k in boss if boss[k]['won']=='0'}
assert all(retry[k]['party']==boss[k]['party'] for k in retry)
def matches(plan):
    pairs=index([r for r in rows('rematches') if r['alternative']==plan
                 and r['encounter']=='bone_warden' and r['matched']=='1'])
    assert all(r['default_retry_win']==retry[k]['won'] for k,r in pairs.items())
    return {k:int(r['alternative_retry_win']) for k,r in pairs.items()}
s,h=matches('staged'),matches('hunt')
assert s.keys() <= h.keys()
def score(results,group):
    keys=group.intersection(results)
    return f'{sum(int(results[k]) for k in keys)}/{len(keys)}'
for name,group in [('all',set(boss)),('Mage',{k for k in boss if k[0]=='mage'}),
                   ('trio',{k for k,v in boss.items() if v['party'].count('+')==2}),
                   ('two scars',{k for k,v in boss.items() if '+' in v['scars']})]:
    common=group.intersection(s,h)
    print(name,score({k:v['won'] for k,v in boss.items()},group),
          score({k:v['won'] for k,v in retry.items()},common),
          score(h,common),score(s,common))
for k in sorted(s):
    print(*k,boss[k]['scars'] or '-',retry[k]['jack'],s[k])
runs=index([r for r in rows('runs') if r['plan']=='assault'])
assert len({runs[k]['cards'] for k in s})==len(s)==8
assert (len(boss),len(retry),len(h),sum(h.values()),sum(s.values()))==(31,12,9,0,3)
```

### Проверка исключений

Из 12 исходных повторов исключены Маг 29004 baseline и risk, Маг 29005 baseline и Следопыт 29005 baseline. У последнего подтверждена только «Охота на поддержку». На всех 12 исходных повторах «Общий натиск» дал 0 побед. Отдельный запрос SQLite по журналу боёв и обеим альтернативам вернул те же восемь строк.

```sql
SELECT a.role, a.seed, a.route, boss.scars, battles.jack, a.alternative_retry_win
FROM rematches a JOIN rematches b USING(role,seed,route,encounter)
JOIN battles USING(role,seed,route,encounter) JOIN boss USING(role,seed,route)
WHERE a.matched=b.matched AND a.matched='1'
  AND a.alternative='staged' AND b.alternative='hunt'
  AND a.encounter='bone_warden' AND battles.plan='assault' AND battles.retry='1'
  AND battles.won=b.alternative_retry_win AND battles.won='0';
```
