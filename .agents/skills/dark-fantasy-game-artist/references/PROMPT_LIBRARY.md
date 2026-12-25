# PROMPT LIBRARY — готовые инструменты арт-директора

**Принцип**: эти шаблоны нужны для внутренней сборки запроса к генератору, а не вместо рисования. При наличии image-generation инструмента и запроса на рисунок запускай генерацию. Указания о размерах/альфе проверяй после генерации.

## 1. Pixel enemy — изометрический рогалик

> Original dark fantasy pixel art enemy sprite: [creature], combat role [role], 3/4 top-down game camera, clean distinctive silhouette recognizable at 64×64, disciplined pixel clusters, limited cool iron and bone palette, a single [magic color] accent, readable armored joints and weapon shape, one consistent top-left light source, isolated full body, no scene, no text, transparent background if supported, production-minded composition, avoid smoothed gradients, avoid painted textures, avoid excessive noise.

## 2. Pixel hero — боковая 2D-игра

> Original side-view 2D pixel art playable hero, [class], [unique motif], [weapon], neutral combat-ready pose, readable head/torso/feet, designed for 48×64 native sprite, restrained palette, deliberate outline and pixel clusters, readable at 1:1, no illustration-style anti-aliasing, clean separated limbs, isolated with alpha if supported, no environment, no UI, no labels.

## 3. Dark fantasy boss — 2D/2.5D

> Original dark battle fantasy boss character [description], terrifying but functionally readable silhouette, asymmetrical signature weapon, three large shape masses, battle-scarred armor, bone and forged steel, controlled deep-crimson runes, intense clear focal lighting, full body, 3/4 game camera, space for attack telegraphs, sculptural design, no branded iconography, neutral background, no text.

## 4. Card artwork

> Premium original dark fantasy collectible card illustration of [subject / action], vertical portrait composition, dramatic foreground-midground-background, single sharp focal point, luminous [accent color] against warm worn armor and deep cool shadows, readable narrative at thumbnail scale, keep outer margins low-detail and top/bottom safe areas free for separate UI text, painterly detailed but coherent, no letters, no numbers, no frame, no logo.

## 5. Item / loot icon

> Original inventory item icon: [item] from a cursed medieval fantasy world, centered 3/4 orthographic-ish isolated object, strong silhouette, game icon readability at 48 pixels, hand-painted metal/leather/bone textures, controlled accent glow for rarity [tier], coherent light from upper left, clean transparent background if supported, no extra objects, no lettering.

## 6. Weapon concept sheet for 3D modeller

> Original dark fantasy weapon design sheet: [weapon], precise front/profile/3/4 views of the same object, consistent length, same engraved motifs and grip on every view, clear material segmentation of cold steel, aged brass, worn leather, visually plausible construction, diffuse neutral studio lighting, clean evenly spaced panels, no fantasy scene, no weapon duplication beyond necessary views, neutral reference background. Note: generated orthographic views require manual consistency review.

## 7. 3D stylized low-poly environment concept

> Stylized low-poly 3D game environment concept, [location], [view/camera], large readable architecture silhouettes, modular stone blocks, dead trees, practical paths and navigable ground, [palette], one consistent sunlight and emissive color direction, stylized faceted materials, game camera friendly, atmospheric depth, no HUD, no text, original world design. This is a 2D concept, not an editable mesh.

## 8. Realistic PBR-looking character concept

> Original game character concept for a realistic 3D action RPG, [identity], layered functional armor construction, visible material boundaries and seams, worn iron, rough leather and linen, restrained [accent] magical details, front 3/4 full-body on neutral background, realistic readable anatomy, studio key light for form description, neutral pose useful for modelling, no cinematographic fog obscuring geometry, no words.

## 9. Tileable background request

> Game-ready-style [stone floor / ruined wall] tile texture concept, top-down orthographic view, evenly distributed modular details, no strong directional shadow baked in, no central unique icon, subdued fantasy palette, visually compatible repeating edges, no perspective, no text. Confirm seam-free quality in an actual tiling test before delivery.

## 10. VFX spell flipbook concept

> Sequence design reference for 2D dark fantasy [spell], stages anticipation → flare → peak → decay, [accent color], crisp visually readable outer silhouette, no obscuring the caster, consistent fixed camera and center, isolated effect on dark neutral background, individual phases clearly differentiated; final animation frames require explicit per-frame generation or editing.

## 11. Gothic UI panel

> Original dark-fantasy RPG interface panel, forged iron edge, aged parchment insert, ritual wax seals, clear central empty content area, high contrast for accessible UI overlay, decorative details confined to frame, symmetric/consistent component construction, no rendered letters or fake placeholder text, clean isolated straight-on view, not a screenshot of a known game.

## 12. Battle fantasy splash art

> Epic original battle fantasy game key art: [subject] faces [adversary], dynamic diagonal composition, physically legible clash point, layered atmospheric depth, wounded banners, cathedral ruins, cold steel against a single vivid [color] magic source, cinematic yet readable silhouettes, large clear focal character, composition safe for title overlay separately, no logos, no words.

## Prompt refinement cycle

1. Первая генерация — крупные формы и композиция.
2. Вторая — устранение проблем силуэта/оружия/анатомии.
3. Третья — унификация детализации, palette и точное назначение ассета.
4. Post-process и file QA — целевая сетка/альфа/края/сборка.

Не обещай, что один промпт гарантирует невыполнимые моделью требования (строгие пиксели, одинаковый вид в 8 направлениях, точные UV, прозрачность при её отсутствии).
