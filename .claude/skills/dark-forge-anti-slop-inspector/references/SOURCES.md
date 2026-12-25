# База знаний и потенциальные инструменты

Проверено по доступной публичной документации 2026-12-03. Ниже первичные материалы авторов/студий, техническая документация и исходные репозитории; не переносить чужие инструкции буквально и не исполнять сторонний код без проверки. Скил содержит оригинальный синтез, не копию статей/чужих SKILL.md. Указание проекта не означает одобрение всех его правил или лицензионную проверку зависимостей.

## Художественные принципы
- Riot Games Art Education — https://www.riotgames.com/en/artedu/the-videos — арт как часть игрового опыта, персонажи, окружение, техарт, производственный контекст.
- Riot Games VFX — https://www.riotgames.com/en/artedu/visual-effects — баланс читаемости, темы и выразительности эффекта; сходство эффектов внутри игры без потери различимости.
- Riot Portfolio — https://www.riotgames.com/en/portfolio-and-reel-suggestions — силуэт, форма, светлота, цвет и timing в VFX, демонстрация этапов работы.
- Pixel Joint, Cure, The Pixel Art Tutorial — https://pixeljoint.com/forum/forum_posts.asp?TID=11299 — pixel clusters, banding, pillow shading, jaggies, noise, palette. Диагностика дефектов и осознанных художественных исключений.
- Saultoons — https://www.youtube.com/watch?v=lfR7Qj04-UA — визуальные примеры форм, палитры, материалов и контуров.
- Animation Mentor — https://www.animationmentor.com/blog/tutorial-12-principles-of-animation/ — принципы анимации как проверяемые наблюдения, не механические обязательные эффекты.
- Animation Mentor, Anticipation — https://www.animationmentor.com/blog/anticipation-the-12-basic-principles-of-animation/ — подготовка движения и порядок реакции/контакта.
- Animation Mentor, Slow In and Slow Out — https://www.animationmentor.com/blog/Slow-in-and-slow-out-the-12-basic-principles-of-animation/ — отличать timing от spacing; ускорение/торможение, намеренная резкость.

## Игровой UX и движок
- Xbox Accessibility Guidelines — https://learn.microsoft.com/en-us/xbox/accessibility/guidelines — практические рекомендации для доступности; не сертификат.
- XAG 101 (текст) — https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/101
- XAG 102 (контраст) — https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/102 — оценивать на худшем фоне, цвет не единственный канал.
- XAG 117 (движение) — https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/117 — визуальные помехи, настройка движения.
- Godot multiple resolutions — https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html — stretch, integer scale для дискретного pixel art, отличия canvas_items и viewport.
- Godot Viewport — https://docs.godotengine.org/en/stable/classes/class_viewport.html — modes nearest/linear, фильтрация, вывод. Проверять версию конкретного проекта.

## Agent skills и автоматизация
- https://github.com/gamedev-skills/awesome-gamedev-agent-skills — выборочные навыки create-game-assets, game-ui-ux, game-feel, godot-animation, godot-shaders; собственные проверки и контракт визуального семейства.
- https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/main/skills/disciplines/create-game-assets/references/art-direction.md — визуальный эталон, оси художественного языка, оценка в контексте.
- https://github.com/muris11/anti-ai-slop — taxonomy UI, motion, imagery; MIT по README; веб-ориентированные запреты не переносить механически в игры.
- https://github.com/nyrthoughts/anti-slop-design — обзор сравнительных подходов к UI; проверять исходные правила, не принимать рейтинг за качество.
- https://github.com/on1659/SpriteMake/blob/main/templates/asset-qa-checklist.md — якоря, sprite sheet, альфа/пустые ячейки; признаки для тестов.
- https://github.com/Retro-Diffusion/pixel-art-fixer — кандидат на восстановление сетки fake pixel art, тестировать на копии; не решает анатомию, стилистику, авторство.
- https://github.com/UnlimitedEditing/ComfyUI-SpriteSheetPack — кандидат для grid/palette нормализации серии.
- https://github.com/alvincrespo/pxl-cleanup — кандидат для очистки спрайтов, MIT по README.
- https://github.com/CregSutherdale/godot-visual-regression — кандидат для screenshot regression, MIT по README; зависит от сравнимого рендера.
- https://github.com/Nokorpo/GDSnap — кандидат для snapshot/diff.
- https://github.com/shohu/godot-ai-test — кандидат для JSON результатов и screenshot comparison; MIT по README.
- https://github.com/NonniGB/godot-production-toolkit/blob/main/docs/workflows/godot-visual-regression-testing.md — capture plan, сравнение, явная приёмка baseline.
- Перед установкой или кодовой интеграцией проверять актуальный LICENSE, версию, зависимости и безопасность, совместимость с имеющимся QA-хабом. Не скачивать всё автоматически. Лицензии сторонних инструментов и их результатов различаются.

## Ограничения детекции происхождения
- https://arxiv.org/abs/2607.24016 — DailyBench, исследовательский препринт: перенос детекторов между современными генераторами/редактированными изображениями недостаточно надёжен.
- https://arxiv.org/abs/2602.07814 — benchmark zero-shot детекторов: результаты зависят от набора изображений/генераторов, один универсальный детектор не подтверждён.
- Эти исследования не измеряют художественное качество и не являются основанием для обвинения автора. Никаких выводов об авторстве по пикселям. Происхождение, лицензия и правила платформы — независимый вопрос; при релизе сверять актуальный Steam Content Survey https://partner.steamgames.com/doc/gettingstarted/contentsurvey.
