# Полотно судеб · Южная дорога · F+B

Владелец утвердил F+B 2 января 2027. [Исходный вариант](https://github.com/zampolit73/Misdeal/commit/d0d26a8d78a383739197227065d66d8d3b6c92cf) и [запись проверки](https://github.com/zampolit73/Misdeal/actions/runs/53240414129) относятся к просмотру при 1280×720 и 960×540. В игру перенесены те же текстуры, шейдер, экран и точка входа. Сценарий записи остался в ветке просмотра.

В F6 открыть `scenes/dev/act2_southern_road_deck.tscn`, начать дорогу и нажать M за столом при выборе карты. Вход ведёт к последней достигнутой главе. На раздачах 1, 5, 9 и 13 доступны соответственно мельница, река, ярмарка и ворота. Открытие сцены возможно с самого полотна и из правого списка. Стрелками выбрать главу. Esc из сцены возвращает на её место на полотне. Ещё один Esc возвращает за стол. Витраж I открывает прежнюю коллекцию C+D.

Сцены описывают текущую дорогу. Ничего не записывается в постоянную коллекцию или сохранение. Четыре главы следуют существующим вступлениям. Изображения обозначают места и не обещают отдельную иллюстрацию каждого исхода. Подпись и последствие берутся из результатов текущей партии. Отсутствие события не считается отказом. Стоимость сверки берётся у действующих правил. У ворот проверяются отдельно ведомость и транспорт. Бой, баланс, награды и раздачи не меняются.

## Проверка в игре

В кампании продолжить сохранение Южной дороги. Убедиться, что открыта последняя достигнутая глава. Выбрать сцену, нажать Esc, открыть «Витраж I», закрыть его и вернуться к исходной раздаче. При повторной загрузке сверить историю, золото и доступные карты. В первом акте M по-прежнему ведёт прямо в витраж C+D.

В GUT запустить `tests/unit/test_road_tapestry.gd`. Для проверки восстановления игрового стола использовать `godot --headless --fixed-fps 60 --path . --script res://scripts/dev/act2_campaign_save_smoke.gd` с изолированным профилем. Тест проходит через настоящую сцену кампании и временный слот. Исходы боёв заданы сценарием. Ожидаются четыре отметки TAPESTRY_CHECKPOINT после 0, 4, 8 и 12 карт, неизменные раздача и слот, возврат фокуса и ноль ошибок.

## Результат интеграции · 2 января 2027

Проверена игровая ревизия [be87cfb9](https://github.com/zampolit73/Misdeal/commit/be87cfb9664ace4ec3255247accaf792ac18aece). [Прогон в Godot 4.7.2](https://github.com/zampolit73/Misdeal/actions/runs/53244135597) проверил 554 из 554 условий сохранения и восстановления, включая вход на четырёх участках дороги. Оба разрешения прошли через каждую главу. Все 22 PNG совпали побайтно с утверждённым просмотром. На Windows [проверены состав пакета и запуск](https://github.com/zampolit73/Misdeal/actions/runs/53244154114). Проверка интерфейса использовала заданные результаты боёв и не оценивает баланс.

## Воспроизведение исходного сравнения

Только в ветке просмотра. Задание `.github/workflows/road-tapestry-review.yml` импортирует игру в Godot 4.7.2 и запускает `res://scripts/dev/road_tapestry_review.gd` с изолированными пользовательскими файлами. Не запускать этот сценарий с обычным профилем.

На пустом профиле задать `XDG_DATA_HOME=/tmp/loom-review` и использовать `--windowed --audio-driver Dummy --resolution 1280x720 --rendering-method gl_compatibility --fixed-fps 24 --path . --script res://scripts/dev/road_tapestry_review.gd`. Второй проход при 960×540 с `-- --compact`. Данные в /tmp/road-loom. Маркеры LOOM_RETURN и LOOM_PASS. В проверке используется start_review(3,2). Карты раздаёт игра, решения выбирает сценарий, победы в боях подставлены. В записи пропущены промежуточные раздачи. Снимки до и после просмотра сверяют раздачу, историю, факты, генератор, исходы, золото, коллекцию и возврат фокуса. Это проверка интерфейса и навигации, не баланса боёв.

## Provenance · 2027-01-02

Project-only references. No downloaded art, licensed game imagery, new fonts or third-party shaders. Map and mill reuse the selected F and B textile panels of the internal concept sheet Misdeal_Act2_Memory.pdf (SHA-256 b5003ad8795f5d8a2caa36036cdc57dca848f102496cf592f508bb8581264e6c). The reference art for that ImageGen study came from Misdeal at 6d222484de1fcc946c236c3a2f2d6d0ca7391592, specifically `assets/pixel/intro/act2_gateway/gart_mill.webp`, `assets/pixel/intro/act2_gateway/road.webp` and `assets/pixel/act2_southern_road/cards/act2_gart_xiii.webp`. Only the left 1072×1080 textile region was packed for the two selected panels. All interface labels and input are live Godot controls. The three additional pictures used those project sheets as references in OpenAI ImageGen. Textures were packed with Godot Image.save_webp at quality 0.935. The CanvasItem shader is original project code. Approved for integration into Misdeal. Distribution clearance is a separate review.

Original input digests (SHA-256)

```
5e0e652ce8791c2f49add72991df131ca69484a157685cbb87d2e45c483cfa99  F.jpg
dd8d80100bab6b63d75291f6ed127a76d2fca1809ee9226d1d76f10af8d2ea51  B.jpg
e880a921f41c261bcc34a94ebebf9d1e12d03d2975d2b710dcf56cd190b54e0c  fair.png
f2de345efa07fc693747121003685eb8a263c3e5b3e8d9b6fd1997bc9c3240de  gate.png
89b632272df9c1cd267f32b6ee0bd0da78018633e252e4045546cba13dd23fed  river.png
```

Art direction for the three new chapters

```
Draw a new square (1:1) original medieval museum-quality NARRATIVE TAPESTRY as the next chapter of the dark medieval game Misdeal. Use only the LEFT square picture area in the first reference as the visual style master; second reference's LEFT is the map of the SAME world and shows what the locations look like. Ignore both right-hand UI panels completely. Your output must be just the NEW SQUARE TEXTILE filling the frame from edge to edge, front-on straight, absolutely NO lettering, no numbers, no text, no headers, no UI, no captions, no panel, no maps, no mock-up, no book or pages, no extra border outside the textile. Recreate the first sample's extremely tactile antique dyed yarn, fine legible satin stitches following contours, old flax linen, deep navy-black ground, antique copper, garnet, russet, smoke-blue, olive, ochre, fine tapering thread shapes. Low, dim raking light. A narrow continuous Flemish millefleurs border of woven gold wheat, red pomegranates and cream star-flowers on indigo around all four edges, two small hanging tassels left and right precisely as in reference one. Entire artwork is embroidered, close carved stitches and embroidered silhouettes, not realistic smooth painted faces. No men in armor, skeletons, monsters or supernatural elements. Visually clear handsome composition with strong silhouettes and hierarchy, a warm focal point, serious facial expressions, detailed faces and hands matching first sample. New scene: 

river
The crossing. An older lean fisherman with a long salt grey beard, knitted navy cap and faded storm-teal tunic, left foreground, has his open rough palm at centre with two copper coins to pay the toll. A younger wary dark-haired ferryman in a weathered russet cloak and leather toll belt on the right faces him, watching the coins. Half-length profile figures, not obscuring scenery. One single beautiful dark crimson sailboat on the wide woven river is the dominant visual icon in the open middle between them, as in the map. Rippling rows of layered dark petrol water with silver stitching, reeds, a wooden pier, ducks and a distant stone arched bridge in pale blue hills. An old embroidered fishing net and small silver fish at the bottom. Crisp evening air. NO bread, no female figure or windmills, no text.

fair
The deserted autumn fair. Two adult refugees in medieval clothing, a tired young dark-haired woman in faded golden ochre hood hugging a tightly bound green blanket bundle at left front, an older bearded man in a brown farmer cap leading a chestnut pack horse by a single leather halter at right. They are passing through the fair from right to left in the foreground, moving towards the edge, both looking back over their shoulders with worried expressions. LARGE readable silhouettes, anatomically good strong profiles. Behind them, a whole sweep of the beautiful striped red-and-gold market tents and fluttering pennants as shown at the bottom center of the map, a little empty stall and two baskets of apples, autumn oaks, smoky hillside with a procession of little wagons, city walls far away. Rich dark-blue ground and dramatic afternoon. No bread handoff, no mill, no ships. Focus on people LEAVING, no soldier, no sword.

gate
The stand at the gate. The very same curly-haired, dark greying bearded, weary rugged carter GART (man at LEFT of the first reference), in the same multiple-patched torn green hooded cloak with burgundy scarf, now standing in the lower centre, facing the viewer, stern and principled, shoulders broad, arms folded across his chest, fully clothed. He blocks the road between two packed wooden covered wagons piled with grain sacks behind him. One small anxious seated carter in plain clothes on the left by the wagon, visibly not free to leave. Large wagon wheel at right. A great medieval city gate rises high in the upper half, as in the second reference, warm light under the arch, a pair of dark burgundy banners with a single golden wheat-sheaf each. Dark blue twilight. Strong central composition. No loaf of bread, no handoff, no woman, windmill or flags on the man, no crown or monsters, no scene of battle. The man is a former grain carter. No outcome is revealed.
```

Packed files (SHA-256)

```
4c25b59eb79169b4c4bcfba93116cb9f622902af32731f669d88d711e03f6f92  assets/story/road_loom/fair.webp
c3981dd2ec046a2e91ac55e0c04e3b17241a06e8775bf0c5c8d91974dddada51  assets/story/road_loom/gate.webp
e696cb530cd90a5bcd031b44f6d4fabf81ea959f8b182ff28e42fc452d32dff7  assets/story/road_loom/map.webp
631473d90cde078ec0c21f78981580121c38619d570d34f49275b4ddf4fd4883  assets/story/road_loom/mill.webp
68d19946426f5f959c1ae2d4001b3b643af3ab6783d6d821e3581e333ebbcba7  assets/story/road_loom/river.webp
1f172dc3205e72548febc16716e6437cab014a8bffaccf59e6d7729384852021  scripts/memory/road_loom.gdshader
```
