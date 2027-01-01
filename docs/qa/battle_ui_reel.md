# Misdeal battle UI film

Review branch `visual/battle/hud-council-glass`. The decision on the HUD is open. This is a visual study only. The player project, combat clock, balance, saves and rewards are unchanged.

## Native footage

- Production baseline [b6f0f23b](https://github.com/zampolit73/Misdeal/commit/b6f0f23b0cf2fce87ee8e40aeb594ce68501e881) with the three-speed selector and tempo C. The film uses 1× at all times.
- [Paired captures in Godot 4.7.2](https://github.com/zampolit73/Misdeal/actions/runs/53135831920) at `cd7974928deb55bee4d54c14ac127efd52971754`, 1280×720, 30 fps, compatibility renderer. The workflow on this branch records the real scene with its normal interface and a second take with the interface hidden. Both use seed 713, Knight, Ranger and Mage. Each take has separate user data.
- Download both artifacts while available, or rerun the capture workflow. Unzip `battle-grave_bell` and `battle-iron_wall` into `$TAKES/grave_bell` and `$TAKES/iron_wall` respectively. Each folder contains `clean.mp4`, `game.mp4`, the matching JSONL and log files, and `revision.txt`.
- `timeline.cjs` matches actor and target identities by first appearance and checks every sample, including position, HP, attack state, timers, wave, speed and combat tick. Rendering stops on a mismatch. The film preserves the actual arena, character animation, hits, spells and sound. The reference uses the game's own UI. The other four presentations use synchronized overlays with the existing dossier portraits and A1 glass. The controls in these overlays are illustrative. No new buttons have been wired to game input.

## Comparison

| Start | Direction | Focus |
| --- | --- | --- |
| 00:00 | Current | Production planning, orders and speed selector |
| 00:22 | A · Военный совет | Wooden plaques, shield portraits, three command slots |
| 00:44 | B · Готический триптих | Arched glass, dimming on damage, cracks at low health |
| 01:06 | C · Театр волшебника | Portrait medallions, HP rings, compact active orders |
| 01:28 | B+C · Витражи и медальоны | Glass during preparation, medallions during combat, glass restored on intermission |

The paired samples matched for all 402 rows on the bell and 779 rows at the gate. The gate cut begins on frame 379. The Mage carries 6/96 HP into wave two. Both captures produced only the virtual display's V-Sync warning in the Godot logs. The fixed-rate movie clock is independent of V-Sync.

Each chapter contains 330 frames of Могильный звон with the staged preset, starting at zero-based frame 11, then 330 frames of Железная стена with assault orders, starting 153 frames before intermission. The player hears the same stereo mix in each comparison. The chapter ribbon sits above the original 16:9 game frame. During review, check command changes at the bell, the Mage at 6/96 HP between waves, and both directions of the hybrid transition at 01:44–01:48. Choosing a layout and testing live control, keyboard focus, and the full editor remain separate work.

## Reproduce the film

Use Bash, Node 24, FFmpeg 7.1 with libx264, and Liberation Serif. Begin at the project root with `TAKES` set to the absolute parent directory of the two unzipped folders. Keep the render output and temporary dependencies outside version control.

```bash
export ART="$(mktemp -d)"
export NODE_PATH="$(mktemp -d)/node_modules"
npm install --prefix "$(dirname "$NODE_PATH")" --no-save --no-package-lock @napi-rs/canvas@0.1.100
cp assets/pixel/ui/squad_dossier_d413/{knight,ranger,mage}_thumb.webp "$ART/"
cp assets/pixel/ui/development_a1/{glass,paths}.webp "$ART/"
cp assets/pixel/ui/combat_hud_v1/orders_frame.webp "$ART/"
cp assets/pixel/ui/battle_ds3_d303/{idle_game,selected_game,fight_button_game}.webp "$ART/"
cp assets/pixel/ui/squad_dossier_d287/{gilt_corner,ruby_crest}.webp "$ART/"
cd tools/battle_reel
for arena in grave_bell iron_wall; do
  SHOW_TIMING=1 node timeline.cjs "$arena"
  for ui in 0 1 2 3 4; do
    bash render.sh "$ui" "$arena"
  done
done
bash assemble.sh
ffprobe -v error -show_chapters -show_streams output/Misdeal_Battle_UI_ABC.mp4
ffmpeg -v error -xerror -i output/Misdeal_Battle_UI_ABC.mp4 -f null -
```

The target is one 110-second fast-start MP4 with five named chapters, 3300 video frames (1920×1164 H.264, YUV 4:2:0) and 48 kHz stereo AAC. Only the review tools live on this branch. The film is delivered separately.
