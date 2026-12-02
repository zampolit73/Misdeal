# Battle HUD Cinematic B · approved 2026-12-02

![Approved concept B](approved_reference.webp)

**Stage:** user selected direction B; this is a concept, not a native capture. Source: OpenAI ImageGen generated on 2026-12-02 from the user's two Misdeal battle screenshots and the existing project arena `assets/pixel/battle/arenas/act2_southern_road/pine_marks.webp` (base b1e2fd7). Prompt direction: frame-free cinematic game HUD, graduated darkening over the actual forest, centered live encounter and progress, gold hairline ornament, flank labels, italic Wizard line and frameless actual order rows. Original 1672×941 concept archived as 1280×720 WebP, reference-only. No third-party reference inputs; original/project-origin review per LICENSE_POLICY, commercial release audit remains open.

Native implementation: `scripts/ui/hud_visual_v2.gd` and `scripts/battle/planning/battle_live_hud.gd`; no bitmap UI or replacement arena/characters. The archived picture is excluded from import by .gdignore. The scene's real status and tooltips, modifiers, phase, orders, animations, transitions, and data remain live. Hero/act-specific features stay identical between acts in appearance. Decorative strokes are native generic engraved leaves/diamonds, not pine-specific art. All top chrome and gradients ignore input except the existing modifier tooltip area.

At 1280×720: vertical fade across (0,0,1280,236), centered progress (440,6,400,23), encounter (350,29,580,44), flank labels, left 308px status (up to 3 lines + overflow tooltip), center Wizard copy (up to 2 lines + overflow tooltip) above existing role/objective notices at y130, right 322px preparation modifiers and 328px live-order overlay at (932,85).

QA: Godot 4.7.2 headless GUT 10/10, 472 assertions; actual Act I, Act II Pine Marks, White Dust, Three Stone Knocks (wave break), Snare on Trail, Watchtower Whistle, authored battle-title fitting, and live executor order/transition checks; D291 battle smoke PASS; license inventory 641/641, 0 errors (8 pre-existing release-review warnings). Native visual acceptance remains open. F6 QA Hub → Act II → Бой → «Метки на соснах», «Белая пыль», «Три удара по камню»; then an Act I battle.
