# Camp IV · art direction comparison

**2027-01-01 · preview only** on `visual/camp/embers-abc`, based on [a96e1386](https://github.com/zampolit73/Misdeal/commit/a96e13860271961796edca9a40032b945bf9e510). No choice has been accepted for the campaign. The existing CampStopPanel, merchant, Table, saves, travel transitions and camp rules are unchanged. The preview is instantiated only by the development script.

## Review

The opening six seconds use the stock CampRest view directly. Ten seconds per alternative follow. The badge, pointer, click rings and cuts belong to the comparison recording. The audio is an original synthetic score with timed effects mixed for the review only.

| Time | Treatment | Motion |
|---|---|---|
| 00:00 | Original | Current illustrated cards and training selector |
| 00:06 | A · Живой лагерь | Continuous abbey landscape, rising sparks, steam, distant birds, shifting light |
| 00:16 | B · Диорама Хранителя | A warm wave reveals a painted miniature scene across the velvet table |
| 00:26 | C · Триптих | Two painted wings open on offset hinges using perspective projection |

The three actions keep their left, middle and right positions. Hover or use Left and Right to preview. While training is selected, use Up and Down or the two arrows to change hero. Activate the action or the lower seal. All quotes are read from the same RunState and camp rules. The existing CampStopPanel handles account changes, serialized state and failure recovery. The lab holds the result for 48 frames after confirmation so the cost remains visible.

## Reproduction

Use a temporary Godot user directory only. The fixture seeds a full knight, ranger and mage squad and resolves four cards. It deliberately fixes gold, wounds and the Ash Chalice offer so every shot starts with the same values. No live user slot is required. After import, for example on Linux with Godot 4.7.2:

```bash
XDG_DATA_HOME="$(mktemp -d)" MISDEAL_CAMP_REVIEW=1 godot --path . --windowed --resolution 1280x720 --rendering-method gl_compatibility --script res://scripts/dev/camp_compare.gd -- --play=B
```

The selector accepts `original`, `A`, `B` and `C`. The [branch workflow](../../.github/workflows/camp-embers.yml) runs the small layout test and the full 30 fps comparison.

## Checks

[Godot 4.7.2 run 53102320622](https://github.com/zampolit73/Misdeal/actions/runs/53102320622) passed at 542e02c7. The import log had no script, shader or parse errors. The software renderer reported an unsupported VSync mode. The comparison uses a fixed 30 fps clock.

- At 960×540, A restored the knight from 106 to 178 HP, B trained the mage with Glass Heart (96 to 54 max HP, 28.8 to 47.52 damage), and C gave the knight the Ash Chalice at 106 to 70 HP. Repeated clicks produced one result each. The test reopened the isolated save after every action.
- At 1280×720 the capture used the same rite for A, B and C. The real panel reported matching HP and a single relic each time. The comparison covers 1,080 frames after the extra startup frame. The 36-second MP4 uses H.264 and stereo AAC. SHA-256 `44a52aed18be91c4ef28013711b601b0c6ccf48f3616426e8ac634f9d6c32d41`.
- When main moved to e6ec53b9 the camp controller, view, slot rules and layout still matched the captured baseline.

## Boundaries

This is an isolated first-rest prototype for a full party. The role illustrations stay fixed while the quoted trainee changes. The dealer and figures are illustrated on the plates. The reveal in B uses two registered paintings. The branch does not include hand rigging or a 3D tabletop model. Before any campaign integration, review smaller parties, alternate protagonists, exhausted training, unavailable rites and the last preparation at XII. Review gamepad navigation and the real transition to Table separately.

## Artwork provenance

Generated on 2027-01-01 for this Misdeal preview using OpenAI ImageGen. The only art reference from outside this set was a project-owned Misdeal game frame from da10e9ed, used for character identity, materials and lighting. Each composition was generated without interface text. The empty velvet view was derived from the B plate. Text, gold trims, selectors, receipt and particles are drawn at runtime. All four plates were converted to WebP at quality 94. Runtime checksums and the original lighting shader are tracked in THIRD_PARTY_ASSETS.json. These records describe provenance for review. Release approval remains separate.

| Original input to WebP conversion | Source PNG SHA-256 |
|---|---|
| a · abbey camp at sunset | `cd2b15db6b4708dfd92aaab19925c9f0999ad13c357d5277bc56b14b37996a63` |
| b · the dealer's miniature camp | `eb6b9440683e4a126164016b12bca5992287ca3c2e3b92b9688ae23dacb21e27` |
| c · carved folding triptych | `8f3a0d52952c20e4690eac74a2c27509677f1f435d32ccedfa6a7a9268822384` |
| d · cleared table for B | `0b1d9d37cde6ba4523aeb02978afaec6125b4039e7b026087589b9e9736de695` |
