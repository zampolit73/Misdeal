# Подвесной гобелен Южной дороги

2 января 2027. Владелец утвердил новый подвес в правой части шатра. Карта и четыре иллюстрации остаются из [первой версии F+B](road_tapestry_fb.md). Альтернативная серия из ff404ea9 в игру не входит. Витраж в первом акте сохранён.

Рисунок в центре берётся из исходной карты. Отдельная текстура содержит древко с латунными наконечниками, кожаные петли и тёмную полосу под подпись, бархат с вышитыми колосьями и бахрому. Оба слоя используют одну подвижную сетку. Древко неподвижно, низ полотна, кисти и бахрома следуют за ветром с задержкой. В F4 свет и ветер берутся у текущего шатра. Рисованный стол использует собственное мягкое движение. Номер главы, буква M и маршрут рисуются отдельно. Путь и раздача при просмотре не меняются.

## Проверка

Начать или продолжить Южную дорогу. На раздачах I, V, IX и XIII проверить метки 1/4–4/4 и положение нити. Переключить F4 туда и обратно. Сверить видимость ресурсов и карт. На переправе проверить «Долг дороги» и отступ до левого шнура. Открыть полотно мышью и через M, нажать Esc во время и после раскрытия. Сверить раздачу и возврат фокуса. Из карты доступен «Витраж I». Прогон сохранений использует временный слот и заданные исходы боёв. При визуальном сравнении начальное значение генератора 2, промежуточные ходы пропущены.

## Запись в движке

[Сравнение в Godot 4.7.2](https://github.com/zampolit73/Misdeal/actions/runs/53254323122) на основе [Волшебника 3.0](https://github.com/zampolit73/Misdeal/commit/ba05fb7db73213438b74e4272880a3fbaf3cdec7). Вариант до — e756d160, после — [36207ed4](https://github.com/zampolit73/Misdeal/commit/36207ed444b77dfab7d3e4942d00755d0b3b717a). Обе камеры при 1280×720 и 960×540. Запись и вспомогательный сценарий хранятся в ветке просмотра.

## Результаты на 2 января 2027

В [сборке с исправленным отступом](https://github.com/zampolit73/Misdeal/commit/9e789d42ef56a02a9dc69e25177a4320c21a5b93) строка «Долг дороги» расположена левее подвеса. На обеих записях цифра 9 у переправы читается полностью. Карта после раскрытия из двух камер совпала с исходной во всех четырёх парах PNG. Проверены щелчок, M, Esc, возврат фокуса, F4, прерывание анимации и неизменность раздачи. В Godot 4.7.2 прошли 554 из 554 проверок сохранения второго акта на границах 0, 4, 8 и 12 карт, с заданными результатами боёв.

[Сборка Windows x64](https://github.com/zampolit73/Misdeal/actions/runs/53254381033) запустилась. В пакете 5373 пути. По сравнению с «Волшебником 3.0» добавлены только текстура подвеса с файлом импорта, скрипт с перенаправлением и шейдер. Запись для сравнения и служебный сценарий исключены. [Протокол проверки](../provenance/windows-reviewed.json). Сборку не публиковали.

## Source record • 2027-01-02

Original text-to-image prop created for Misdeal in OpenAI ImageGen through ChatGPT under the project account's applicable tool terms. No external images, models, type or samples supplied. Owner selected this prop in the Misdeal project on 2027-01-02. Reference for the insert is the existing in-game F+B texture, composited at runtime only. The original five pictures and their shader are not part of the replacement. No exclusivity or commercial release approval inferred. The shader was written for this prop in the Godot shading language.

SHA-256

- Original RGBA PNG 1254×1254, 773b0cd553735fa9b438f5bc4d49da3c385c736d5a9a9bf49e445b679af0682f
- assets/story/road_loom/pavilion_hanging.webp, Godot WebP 0.964 with alpha, b776bed7dc97573313455c51c2c4201be0b43cbf894b2eaf868e28c5bbf07c27
- scripts/memory/road_mount.gdshader, 9a5dcfeda558d10fab2d52b966334650c3b2f19a93baa0fd3127b13afa9a855e

Generation prompt

```text
Create a single isolated complete game prop with real transparent alpha background, square canvas, straight front orthographic elevation. This is a matching accessory for the lavish burgundy velvet tent of a sinister medieval game master. A short squarish hanging TAPESTRY SURROUND for mounting a miniature woven map later. The only subject is the handcrafted object itself. Ultra-premium dark medieval fantasy game inventory asset, precise crisp hand-painted illustrative realism, cinematic raking amber gilded edge light from upper left, rich dark shadows. Bold recognizable silhouette when reduced to 175 pixels. Symmetry with tiny differences of wear.

A very straight horizontal patinated walnut staff AT THE TOP with two beautiful sculpted antique brass finials shaped like stylised sharpened wheat buds, individually modeled brass collars, tiny high relief. It is a hanging BAR ONLY ON TOP, no pole on bottom. Five broad oxblood leather straps fold over it and support a heavy square cut of garnet velvet. A short knotted golden tassel hangs on either side from the rod ends, flanking the lower corners. No rope or loop ABOVE bar. Large central rectangular BLANK INSET in plain dark ink-blue cloth, nearly flat and smooth with subtle natural weave, ready to receive artwork in engine. Absolutely NOTHING on the inset. Sides of textile are narrow wine-red velvet borders embroidered with spare, legible mirrored gold wheat sprigs. A thin inside line of raised gold couching. Narrow top, satisfyingly deep lower hem. A very DARK unadorned 13% band of aged plain reddish-black leather straight across the entire bottom hem, bordered with a single fine line of gold stitch on top and bottom, a tiny brass stud at each extremity. Blank so later the game can render separate text here. Beneath it an uneven short fringe of dense old gold silk. Everything soft, aged, slight nicks, careful artisan stitching, tactile. Avoid overdecoration. No gemstones, no royal crowns, no excessive fantasy flourishes.

Composition matters. The inset takes at least 72 percent of image WIDTH and 59 percent HEIGHT. Cloth about as tall as wide, vertical straight outside edges, inner area perfectly rectangular. Just enough upright folds to be real, not crumpled. No lettering, NO symbols inside, no drawings or map inside, absolutely no writing or letters, no natural background or scenery, no tent, no wall, no table, no shadows outside the prop. No perspective or tilt. Leave 3% clear transparent safety room around all extremities. No cropping. One object, polished production asset.
```
