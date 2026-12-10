# Reference Gap Closure 7.0 — wind-down and player acceptance

## Актуальный итог — 11 декабря 2026, runtime 9cfb2c7

Этот раздел заменяет прежние статусы ниже; исторические доказательства сохранены. Исследование 412 референсов не возобновляется. **Очередь проверенных локальных улучшений завершена, полная игровая приёмка — нет.** Предыдущий интеграционный прогон [48643392104](https://github.com/zampolit73/Misdeal/actions/runs/48643392104) на f057467: 515/515 GUT, 508 маршрутов QA Hub, 22 боевых сценария, 72/72 Travel. После него внесены два подтверждённых визуальных исправления [48646155257](https://github.com/zampolit73/Misdeal/actions/runs/48646155257) 9/9; общий CI [48647358145](https://github.com/zampolit73/Misdeal/actions/runs/48647358145) ещё выполняется. Ни одна техническая проверка не заменяет приёмку на Windows.

| QC | Подтверждённая работа / ограничения | Осталось проверить в игре |
|---|---|---|
| 01 | Масштаб и контакт проверялись на отдельных сценах | Оба акта, 1×, ноги и перспектива |
| 02 | Travel 72/72; живые эффекты на зарегистрированных аренах | Естественность движения в обычном забеге |
| 03 | Unified Card regression на f057467; утверждённый арт сохранён | Материал, швы, физичность |
| 04 | Новый reader HP виден в первой строке реального кадра | Длинные/недоступные карты, ПКМ/F, фокус |
| 05 | 9/9 native UI, исправлено переполнение HP панели | Контраст/масштаб на Windows |
| 06 | QA Hub 508 и native control routes | Реальная мышь/клавиатура, модальные окна |
| 07 | 22 сценария планирования + специальные случаи | Редактирование насыщенной расстановки |
| 08 | Фактический урон, компактный HP отряда | Читаемость массового боя |
| 09 | Battle→Reward→Table, прогноз развития, F6 рынок | Реальная покупка, повтор ввода, награды |
| 10 | Native UI motion, Travel 72/72 | Темп, пропуск, восстановление ввода |
| 11 | Knight/Ranger оба акта 126/126; Mage 3 поражения seed29003 | Ручной save/relaunch, естественные концовки |
| 12 | Точечные последствия дороги в F6 opt-in, не F5 | Обычные последствия решений; не все 24/63 приняты |
| 13 | Native выбор класса и досье, утверждённые герои | Идентичность Мага и остальных в бою |
| 14 | Амбар, перехват, зарегистрированные роли | Роли врагов в реальном бою |
| 15 | Названия/описания реликвий и HP-прогноз | Мышь, детали и понимание эффекта |
| 16 | Контакт и тайминг в отдельных сценариях | Остановка, поворот, удар при 1× |
| 17 | V2 вода и сено в main, колесо статично | Заметность анимаций, FPS; V4/V5 не утверждены |
| 18 | Локальные эффекты цели, перехвата, лечения | Отмена, пересечения, завершение боя |
| 19 | Локальные звуковые правки | Слуховая проверка на устройстве пользователя |
| 20 | Реальные маршруты Continue, техдолг teardown открыт | Пауза, перезапуск, восстановление |
| 21 | Отложено владельцем | Q08 и права/релиз отдельно |

**Приоритет:** один нормальный F5 забег по [короткому сценарию приёмки](OWNER_ACCEPTANCE_2026_12_11.md); затем только конкретные дефекты. Не расширять F6 эксперимент в обычную кампанию без решения владельца; не запускать новый подбор seed Мага; не объявлять закрытым ранее красный строгий Kennels teardown. Ни один QC не объявлен полностью принятым без соответствующей проверки. Q08 и Kennels 5.11 остаются отложенными.

2026-12-10. This checkpoint includes all fifteen runtime improvements. The **new-candidate queue is complete**, not the 21-criterion audit. Final damage caption candidate passed 12/12 and was integrated; combined main regression not yet green. No packaging or publication.

## Player feedback — reopened QC-17

QC-17 player visibility checkpoint: Mill V2 A/B both SUCCESS at 64bed34, artifacts A 16416645572 SHA256 152101d596e2fd40ff394b65bde8f61299639f05f3c1310c84acd283192d326d, B 16415921959 aa4058a6ff0f8a92f510ef683b17269aadbe6e6fd95eedd5a23a1e4bf13009e7. CRC/revision/all 11 manifest hashes each checked. 561 samples, 2871 exact non-overlay rows equal, PCM hash identical 17c6653060dcffce3c61ad68f2b1cf64406e177fe2726555abca7b497640ff8b. Six native PNG pairs: 7832–7935 changed pixels, ZERO outside three source-registered water patches. Adjacent prep frame pairs >=10 channel change count V1 2123–2247, V2 3696–3806, approx 70% increase, not a subjective motion scale or FPS measure. Full frame stills inspected and native MP4 files provided for owner playback, not independent 1x human visual approval. V2 area still <1% full screen, retain candidate pending perceptual review. Hay B SUCCESS artifact 16415979932 SHA256 c73595906edd58f9da8cd3c2ece4b55258c169baaee3575cd9f5b9334f102bba, CRC/revision/11 manifest checks verified, 894 samples; native MP4 provided. A failed due to unavailable FFmpeg before import, rerun only failed job accepted; [48566006003](https://github.com/zampolit73/Misdeal/actions/runs/48566006003) attempt 2 in_progress, no paired Hay acceptance yet. Inspect actual wheel source: near face is perspective-projected, baked spokes behind masonry; no reusable separate wheel asset in tree. New opt-in experimental geometry pilot [354a614](https://github.com/zampolit73/Misdeal/commit/354a614191a29865b95669d033caaa52de597c82) branch qa/arena-mill-wheel-pilot based on V2. Eight radial spokes with source timber sampling rotate at .84rad/s inside projected near face; fixed baked rim/paddles/axle and source-coordinate stone occlusion guard; small approximated stationary backing from original dark gap, NOT an extracted complete wheel, no new imported art. QA A=water V2, B=water V2 + wheel only; default uniform false; native run not yet listed. Need inspect full-size video/actual pixels including stone seams and no mechanical/audio change; if reconstruction looks artificial reject, do not promote merely on test pass. A complete wheel with independently separated front/rim/paddles/occluders is a separate art task, not implemented. No runtime changes to main or commercial release. Next inspect Hay A retry and wheel pilot, keep user visible criterion.

QC-17 visible motion V2 continuation: actual campaign `_open_battle` uses DECK_BATTLE for both exact cards (only Red Sails receipt/market dispatch elsewhere), authored backdrop living_enabled default true, both live V1 flags true. No proof of owner's local build/encounter. Native run [48566006003](https://github.com/zampolit73/Misdeal/actions/runs/48566006003) at 64bed34: Mill V1 A job 149220812343 SUCCESS, artifact 16416645572; Mill V2 B 149220812843 and Hay V2 B 149220813089 in import at check. Hay V1 A job 149220812970 failed BEFORE Godot import/capture due to runner apt error 'Unable to locate package ffmpeg', only 179-byte revision artifact 16416336110. Requested single failed-job rerun; GitHub refused 403 because workflow still running. When terminal, rerun only failed infrastructure job once (same revision), preserve successful artifacts; if paired evidence remains unavailable, explicitly report blocker rather than promote. V2 is not in main. Do not infer perceptual quality from A or prior V1 tests. F6 direct route instructions added to QA_HUB for owner to distinguish affected fights; no new runtime or other candidates.

2026-12-10 owner actual play feedback: new animations were not noticeable. Reopen QC-17 visual acceptance only; technical A/B pass was not sufficient. Main a05ebde has both flags true and exact production dispatch only for act2_burning_hay (Подожжённое сено) and act2_mill_channel (Мельничный рукав); no new animation on all arenas. Local analysis of previous raw PNG A/B Mill samples 0/30/59/180: 5975/6012/6101/6078 changed pixels of 921600, ~0.65%; 2081–2149 pixels >=10 channel difference. Original waterfall displacement <=1.9px, smoke <=3.2px, flame horizontal <=4.5px before masking. Owner's specific observed card/build unknown; do not claim local setup confirmed. V2 candidate [64bed34](https://github.com/zampolit73/Misdeal/commit/64bed34739e5fba2774aa8feb822cc495b04b7f0) branch qa/arena-motion-visible-v2; native [48566006003](https://github.com/zampolit73/Misdeal/actions/runs/48566006003) queued. Both shaders retain V1 path (uniform false default), candidate B increases directional flame stretch/smoke rise and adds sparse 7 source-local embers; waterfall has downward travelling highlights and stronger reflection packets, exact previous region bounds, no wheel/architecture/floor change, no imported art/gameplay/audio changes. QA A=live V1 vs B=V2 on actual production-initialized shader, not static A; six native full-size PNGs per route/variant, actual natural motion and PCM, terminal freeze. Compare actual clips at 1x full scene, no mechanical change, outside allowed region equality on PNG, no distracting obstruction. Native results pending; user perceptual approval required, do not automatically declare closed based only on nonzero pixels. Candidate not in main. Use F6 scenes/dev/qa_hub.tscn → Act II/Battle exact titles for quick local review after promotion. No other new cosmetic branches or Q08 release.

## Scope and evidence

412 reference records: 207 visually verified (180 static, 27 distinct-frame), 205 H without independent visual confirmation. Available-evidence research complete. Do not re-research inaccessible material without a concrete design need and a new access channel. Existing scoped technical evidence includes 492/492 GUT at prior revision 31cad2c, not a current full regression. See [crosswalk](REFERENCE_GAP_CLOSURE_7_0.md) and [handoff](REFERENCE_GAP_CLOSURE_HANDOFF.md) for exact run/artifact references.

## Fifteen local production improvements

| Item | Outcome |
|---|---|
| Armory | Prep HP/caption ownership |
| Mill | Live caption stability and ownership |
| Jack | Conditional occlusion contour |
| Homunculus | Differentiated warning and spill visuals |
| Fate history | More readable event text |
| Fate cloth | Background repair; residual seams |
| Trapper | Real trap progress and snare cue |
| Banner | Actual recipient support links |
| Travel | Local fades and contact cue requests |
| Scout | Intercept timer on actual objective actor |
| Medic | Healing cue follows actual recipient |
| Relics | Dossier names and full tooltip text |
| Burning Hay | Local flame/smoke motion |
| Mill Channel | Local cascade/reflection motion |
| Damage captions | Actual HP loss, full strike intensity retained |

## All 21 criteria — remaining acceptance

| QC | Status | Next acceptance, not automatic new implementation |
|---|---|---|
| 01 Scale/perspective | Partial | Actual feet and readability at 1x in both acts |
| 02 Environment/Travel | Partial | Natural motion and event props during play |
| 03 Physical cards | Partial | Human review of material and residual seams |
| 04 Card inspection | Partial | Long and disabled content, return focus |
| 05 Typography | Partial | Supported Windows viewport and contrast |
| 06 Input/modals | Partial | Keyboard/pointer, cancel, no click-through |
| 07 Planning | Partial | Dense formation editing and target recognition |
| 08 HUD identity | Partial | Damage caption integrated after 12/12; residual live leaders and density |
| 09 Reward/shop | Partial | Real purchase, reward, Continue and duplicate input |
| 10 UI motion/result | Partial | Natural-speed transitions, input recovery and skip |
| 11 Save/Fate | Partial | Three protagonists/endings and process restart, intermediate writes |
| 12 Event consequences | Partial | Representative real choices and downstream consequences; full 24/63 inventory not globally accepted |
| 13 Hero identity | Partial | Mage hood identity variation owner review; retain approved skill art |
| 14 Enemy readability | Partial | Natural role identification in different formations |
| 15 Relics | Partial | Actual mouse tooltip and additional detail states |
| 16 Locomotion/contact | Partial | Stop/turn/recovery, subjective contact at 1x |
| 17 Arena motion | Partial | Natural-speed motion, hardware performance, remaining profiles |
| 18 VFX truth | Partial | Cancel/intercept/terminal cleanup across other encounters |
| 19 Audio/readability | Partial | Listen on target device; no new audio without rights |
| 20 Menu/Continue | Partial | Pause/Main/relaunch, corrupt-save recovery |
| 21 Release/rights | Deferred | Owner paused Q08, ten strict blockers remain |

## Next action

1. Damage gate [48562504150](https://github.com/zampolit73/Misdeal/actions/runs/48562504150) passed 12/12; exact tested runtime and tests integrated. Check the latest main integrated regression. No extra branches or broad reruns merely for cosmetic polish. 
2. User pulls main, launches ordinary F5 on Windows, plays one continuous run through both acts with real choices, at normal speed, then returns to menu and resumes. This is player acceptance, not a forced F6 fixture. No requirement to cover every permutation in one run.
3. Prioritize findings: P0 crash/data loss/softlock; P1 misleading rules, unusable UI or unreadable battle; P2 conspicuous visual/audio defects; P3 minor polish. Open only concrete reproducible P0/P1 or owner-selected P2. Do not restart research or repeat already verified isolated tests.
4. Preserve approved design. Observe physical card interaction, combat readability, travel, rewards, save/relaunch, both new arenas, audio. Record scene/card, symptom, steps and screenshot/video if available; never equate CI assertions with player approval.
5. No commercial release, export or distribution until explicitly resumed.

## Limitations

Paired native captures demonstrate local behavior and mechanical equivalence in the selected fixtures, not a full natural campaign on the owner's machine, subjective audio or visual quality, all possible outcomes, or target-device FPS. Fifteen live improvements, no pending local candidate, no claim that all 21 criteria have passed.
