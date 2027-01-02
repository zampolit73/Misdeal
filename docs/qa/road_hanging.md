# Гобелен на столе Южной дороги · просмотр

## Вышивка при лунном свете · просмотр 2 января 2027

[Предыдущая версия](https://github.com/zampolit73/Misdeal/commit/db28df5dd2b431a3ddacdf65357742a807511a12) сохраняет те же управление и положение на обоих столах. На новой карте луна отделяет руины от неба. В открытых сценах проверить клеймо на хлебе, два паруса и плату рыбака, уход людей с ярмарки и Гарта между телегами. Гарт у ворот должен быть узнаваем по первой главе. На арочных миниатюрах проверить читаемость лиц. Акцент света ограничен тёплыми нитями, тёмная ткань остаётся матовой. Нить и метки следуют за новым рисунком. Все изображения используют встроенные уровни детализации при импорте. Загрузку, сюжет, первый акт и данные партии не меняли.

Ветка для сравнения. Решения об утверждении этой версии и переносе в main пока нет. При переносе исключить сценарий записи и его workflow, обновить проверку пакета Windows на фактической сборке.

## Сценарий проверки

Кнопка MemoryWindow второго акта использует карту `assets/story/road_loom/map.webp`, контур нити и число пройденных глав из [F+B](road_tapestry_fb.md). Положение и зона нажатия взяты из прежней навигации. Кисти и нижний край следуют за тканью. В режиме F4 порывы приходят из текущей погоды шатра. На рисованном столе используется тихое колебание. Древко и окантовка рисуются в Godot. Перерисованы пять существующих панелей. Пути и UID сохранены.

Для проверки запустить Южную дорогу. В обоих режимах открыть полотно кнопкой и клавишей M, затем закрыть через Esc. Нажать Esc и во время раскрытия. После закрытия остаются те же карты и фокус на кнопке. Сверить счётчик от 1/4 до 4/4. Из открытого F+B проверить «Витраж I».

Сценарий записи использует временный профиль, один и тот же маршрут с начальным значением генератора 2 и игровую презентацию F4 в изолированной сцене. Промежуточные победы в сценарии заданы. Сравнение при 1280×720 и 960×540. Для проверки загруженных партий отдельно выполняется `act2_campaign_save_smoke.gd`. Сценарий записи и его workflow остаются в ветке просмотра.


На четвёртой отметке запись открывает карту, выбирает первую главу на рисунке и переходит вправо до ворот. Дважды нажать Esc для возврата за стол. При повторном входе проверить четыре области на карте и отдельную метку мельницы. Локально дополнительно проверены 512 комбинаций условий описаний в изолированном тесте.

## Source record • internal art review

The sole reference inputs are the five project textile panels at db28df5dd2b431a3ddacdf65357742a807511a12, with authorship, source and earlier hashes in [the original F+B record](road_tapestry_fb.md). Tool: OpenAI ImageGen via ChatGPT, 2027-01-02. Requested by the project owner for an in-game image upgrade. The new map references the prior map. Each chapter references its previous counterpart followed by the new map. Gate also uses the new mill as the third reference for Gart. The first river study was used only as an intermediate reference for matching the second sail with the new map. The two-sail revision is the one packed as river.webp. All 1254×1254 originals were encoded with Godot Image.save_webp at quality 0.935, without resizing, resampling or paintovers. Current Shader is project code derived from the first version. Tool terms are those of the project owner's account. No outside models, images, fonts or code incorporated. This checks input provenance for a preview and does not constitute release clearance or a claim to exclusive copyright. The prior art approval does not apply to these replacements.

SHA-256

```
64cfa8bc393f1e3d7070bbc4003bec970d5acb613d7a1f09e77da20bc95e9237  src/fair.png
518779a5cbc4dc24f06c71971513a454f7ac43a333aa664b39ac925b215aa6e0  src/gate.png
0d2b79bfb35dec6160900e802b6d796720ee9e23c8b46f628814e89a0e55b287  src/map.png
44cb94bdff9ab15a195a9dfb4dd226108b1ae598b39650521505b88a2746e562  src/mill.png
108f9b6dcbe014665f0bd7aba675cc1e3744c68acb868bb14fdee6b0858e95fe  src/river-study.png
5b5417e0246931e26857fa3d93fb0907ba8a1d4c493d3a97407bb2372aa10b78  src/river.png
bd9bff99695cbcafc048f94cf557708f393ea5b25a0ed6bae8ca638151257c91  scripts/memory/road_loom.gdshader
8f2951e7477562dda01a47a0af7e884e7da0320bbf628c4fe96bf2c59119f480  assets/story/road_loom/fair.webp
c69528a53389026e3a735b6cfba96e90aa73a0b0bd752604f6cef83b3e3c428b  assets/story/road_loom/gate.webp
9cddb37670912ad46846300ca484797fef3ae928e418d4d8016c52ceb7edd015  assets/story/road_loom/map.webp
798e7c7296865a494b47da50a82a226e6239730d707c6e06558e3e8fcbab5498  assets/story/road_loom/mill.webp
e199e2909a069faf0ace8e2aaf564481154b0c5b47d7c6f86e8a06fa607b4dfe  assets/story/road_loom/river.webp
```

### Generation record

Shared art brief

```text
Create ONE SQUARE, full bleed, straight-on game-ready textile illustration. A top-tier dark medieval fantasy storybook sequence for the game MISDEAL. Art direct a major new version of this specific embroidered image. Exceptionally beautiful, tactile & legible. The style is a master goldwork embroiderer's handmade relief tapestry: densely laid silk in long curved directional stitches, selected raised edges of antique metal wound thread glinting in raking light, rich areas of deep midnight indigo fabric with visible matte warp. Sculpt shapes WITH the threads. Vary stitch direction, thickness & length by surface. Cut out the uniform crunchy speckle; design big simple shapes of light against shadow so the scene reads in miniature. Cinematic depth, starkly separated silhouettes, elegant asymmetry, and luminous atmospheric perspective like colored woodcuts. Midnight ink blue, malachite teal shadows, oxidised brass, subtle pale silver-blue, garnet velvet red and honey-gold highlights on the most important details. Ominous, poignant, human. No photorealistic landscape, no CGI render, no oil painting, no pasted canvas filter, NO neon. The art IS the embroidery, photographed dead straight, edge to edge, flat light on a flat plane, no hanging cloth folds, no wall, no mockup, no words, no lettering, no diagrams, no labels, no logo, no UI.
```

Map instruction

```text
The first image is the precise cartographic layout to upgrade. The final image is a single SQUARE MASTER ROAD MAP, not a detail vignette. Retain its four landmarks, groundplan and path exactly in place, reimagine LIGHT, silhouettes, atmosphere, detail. Design large distinct bright shapes so it also reads as a stunning icon. The river is a moonlit, swooping, dramatically dark peacock teal S of laid silk with spare moon-silver curved threads. A much larger solitary 2-masted boat with 2 billowing wine-RED embroidered sails against the river at (73%,50%). On the left near (18%,36%) a single proud old mill with four proper pale flax blades, strong outline against storm blue. The market at (49%,58%) with three large peaked red and ivory striped tents and pennants. The great black castle gate at (77%,21%) a luminous opening with two garnet wheat banners, receding spires and solemn vertical walls. At upper left a big round antique pale gold moon behind streamlined embroidered storm clouds, 3 little swallows, blue ridges and single lonely ruin. At lower left a bold vignette of the same hooded, curly-haired bearded carter in moss cloak and red scarf passing a golden loaf into the hands of a kerchiefed woman, towering golden grain heads, richly stitched curved ears of wheat at bottom. Keep them LARGE, simple clear silhouettes. Deep areas of negative space. Carefully integrated SLENDER 2% frame with woven wheat chevrons and four distinctive mitred corners in antique gold. Most important: only ONE single thin dull OLD BRASS cord tracing the original route, never bright, never glowing, never double, never dotted. Keep its exact curves: starts bottom left in wheat, passes UNDER the bread group then curves up around their RIGHT to turn LEFT just BELOW tents, then wraps around the LEFT of them to mill and across the arch bridge to the castle gate in upper right. The game draws its own glint over this later. No other route thread. No text. Fully use the square.
```

Chapters, shared direction followed by the appropriate description

```text
The FIRST reference is the story scene to recreate. The SECOND is the NEW MASTER MAP for style, colours & lighting. Bring this one single scene, not the map, into this jewel-like high-contrast night world. Match the threadwork of the new map, distinct FOREGROUND and softer, bluer, simpler background silhouettes, larger areas of saturated near-black indigo between light motifs. The faces are the most important; truthful anatomy, intelligent eyes and emotional acting, chiseled like fine woodcuts under selective amber rim light, volumes made from curved satin embroidery. Keep the same identities and clothing, go further on personality, camera placement and drama! Retain a single delicate, coherent outer border from the FIRST reference: a narrow band of muted gold wheat sprigs, curling vines, dark tiny red pomegranates on indigo, 4% margin all sides. No map route thread. No monsters or magic effects. Subtle and evocative like a priceless and slightly worn royal textile art heirloom. Square, no type, fill the frame.

mill
HERO SHOT ‘Bread with a crown’. An intimate close two-shot of the same middle-aged carter Gart with herculean shoulders, curly dark hair, thick greying beard, patch on green cloak & garnet scarf at LEFT, troubled yet compassionate, and the proud older woman in an ivory kerchief at RIGHT looking at each other over a single loaf he's giving to her. Powerful chiaroscuro and human emotion without melodrama. Particularly clear HANDS, his on the left and hers on right; they cradle the same round large loaf, the centre of attention, bearing a beautiful tiny three-point crown scored as a baker's stamp in the golden crust. No metal or actual crown. His and her profiles lit against the thin gold last light over a dark teal hillside. Four pale blades on one small windmill in the gap beyond them; a few swallows. Spectacular amber wheat sheaf and two poppies against the shadowed field beneath their hands. No houses or ship.

river
‘Price of passage’. A lonely old fisherman on left, long wispy silver beard under a dark watchcap in his patched deep teal homespun, shoulder net, a few silver fish caught at bottom left. His ONE weathered hand reaches to the right from his cuff, palm up, fingers relaxed, two large burnished copper coins lying cleanly in his palm in the centre; a younger, brooding watchman on the right, with tousled dark hair, maroon coat and tall oar, eyes the coins. Two weathered faces and the coins catch lantern light. Preserve tense profiles. The eye is drawn from coins up via wavering RUBY reflections to a very striking and BOLD small medieval sailing boat with the same two garnet red wind-filled sails and fine rigging from the second reference behind them, sweeping over midnight petrol teal silver-threaded waves. Far blue bridge and silver light on distant fog over the river. Calm negative space behind actors. No bread, mill or tents.

fair
‘The empty stalls’. Dramatic diagonal of figures walking out of frame to the left, crowdless fair behind. Wind blows left. Make the woman the hero: a frightened adult young woman at near LEFT in ochre hooded mantle over dark curling hair, clutching a single dark green tied blanket bundle, bravely looking back over her shoulder to the right. A weary older carter in cap, russet and indigo clothes guides a dark chestnut pack horse with white blaze by a simple leather lead, to right, further back. The three have distinct clean silhouettes. Confident careful profiles and correct hands and horse bridle. Intensify the anxiety of departure: a few windblown maple leaves cross the indigo dusk sky, last light of an empty abandoned tent, rich red/ivory striped peaked pavilions with long windswept pennants, an upended basket with three fallen red apples and cart tracks, distant castle on the hill in blue mist beyond. A quiet sense the families must hurry. No ship, bread or mill. No gold route line.

gate
‘Master of the road’. The exact same curly dark haired, thick salt and pepper bearded, weathered mid-life former carter GART in patched dark green cloak with burgundy scarf from the third reference (bread giver at left), now standing centre arms folded, an immovable bulwark blocking the way. Low heroic camera, his torso and head larger than in the original. His face is the precise dramatic focus. Amber backlight around the silhouette of his unruly hair. A commanding, troubled, morally ambiguous stare into our eyes under the shadow of his brows; human and careworn, a man with a choice. Dramatic silhouettes of loaded covered wagons with grain sacks, a waiting, worried seated driver to left of Gart, huge wooden wheel on right. Framed by the twin garnet swallowtail gold wheat banners at the gate, dark grey-blue towering battlements behind, the opening of the pointed arch with a raised portcullis framing his head with the light of sunset through it. Preserve the enormous sense of weight of the gate. No halo, no crown, no armour, no bread, no sword, no outcome revealed.

river, final local edit
Precise continuity correction to FIRST illustration (the scene of the fisherman and the toll collector). Return the identical illustrated square embroidery with ONE local change: Replace the single-sail boat between their heads with the beautiful TWO-MASTED, TWO-RED-SAIL wooden river trader from image 2. Exactly two distinct wind-filled deep red sails, larger sail at LEFT, small sail to the RIGHT, their pennants and the silver rigging of the map reference; crisp silhouette against the river. Keep the silver-edged waves and ruby reflections under the vessel. Keep everything else: leave both characters, eyes, gestures, five-fingered hands, two copper coins, pole, clothing, fish, bridge, frame with ornaments, deep black-blue contrast, embroidered threads and textures EXACTLY as reference 1. Match the finesse of directional silk stitches and dark negative space. No other added elements, no text or UI. Square aspect ratio. One complete face-on tapestry.
```
