# Camp IV · B on the live table

January 1, 2027. Review branch `visual/camp/b-live-table`, starting from [09d02d1c](https://github.com/zampolit73/Misdeal/commit/09d02d1cdd37a0a1c9fae2f960f657659813bbde). The branch adds a review entry point. No default scene, balance value, campaign data, player setting or save format changes. No approval or rollout is implied.

## What to look for

| Film | View | Construction |
| --- | --- | --- |
| 00:00 | Previous B | A four-second excerpt of the illustrated camp from [the earlier review](https://github.com/zampolit73/Misdeal/commit/542e02c7edac8aee456f6d839b79ef5c340b1db9) |
| 00:04 | B1 · Единая диорама | A single relief on the leather. The scene reads the camp contour from the earlier image. The silhouette, graded depth, arch apertures, contact shadow, flames and lights sit in world space. |
| 00:18 | B2 · Три миниатюры | Three independent 3D stands. A pleated pavilion and hearth, a training ground with an arrow that strikes the target, and a stone arch bearing a ritual offering. The existing camera moves in to inspect them and eases back out. |

The two live stagings share a view, a real Table and the same controls. The presentation temporarily hides the card surface, locks the spread, keeps both physical stacks and leaves the dealer, the window, cloth, books and candles in the current hall. The upper rail is split to avoid covering the dealer's face in the wide shot. The dealer performs his usual idle animation and reacts after acceptance. His hands do not physically pick up these pieces.

The new script builds the existing Table with a pending stop. Under a scripted SceneTree, TablePresentation deliberately skips installation. The harness therefore mounts the same table_scenery.gd on Table. CampDisplay replaces the child visual only. The native CampStopPanel owns the write and save. The view keeps the receipt onscreen, restores hidden nodes and lens, then invokes the existing table resume callback once. The controls run only in this test entry point. The movie uses its own comparison labels, pointer and separately mixed original synthetic music and Foley.

## Repeat locally

Use a disposable user data folder. The script selects a knight, recruits a ranger and mage, resolves four cards and fixes gold, wounds and the offered Ash Chalice across shots. On Linux after importing in Godot 4.7.2:

```bash
XDG_DATA_HOME="$(mktemp -d)" MISDEAL_CAMP_TABLE=1 godot --path . --windowed --resolution 1280x720 --rendering-method gl_compatibility --script res://scripts/dev/camp_table_review.gd -- --play=B1
```

Change B1 to B2 for the second staging. Hover the props or focus the bottom choices. Left and Right move between actions. Up and Down on Training or the small arrows cycle through the party. Activate the lower seal or the action. The [workflow](../../.github/workflows/camp-live.yml) has the exact scripted comparisons.

## Native checks

[Godot 4.7.2 · run 53104000030](https://github.com/zampolit73/Misdeal/actions/runs/53104000030) passed at 689e8d3d. Both variants ran at 1280×720 and 960×540 on isolated profiles with an identical roster. Both changed training twice, selected the rite, activated confirmation twice, checked the single response and read the saved slot. The knight went from 106 to 70 HP, with one Ash Chalice and 65 gold. In all four cases the fixture released the stop, restored the spread, returned the lens to 45° and resumed the live scene. In this seed the wizard immediately offers his wager before the fifth choice. The movie keeps that natural transition. The driver logged unsupported VSync on software rendering. No script, import or shader errors were reported.

The 32-second MP4 combines 96 frames from the prior B review with 336 frames per new variant at 24 fps. The extra startup frame and the one-frame gap between independent runs are excluded. Both the native film and the quick mobile screenshots show this full-party fixture. Quick stills were composed using the same stage in an isolated local Godot 4.8 layout check with controlled values, while the film was recorded in the full 4.7.2 project. MP4 SHA-256 `b7d9c9edc867455ec129a916def6e5c88a90ce41abe09fc30a40cc9038e408a1`.

## Boundaries

This study covers Camp IV with three heroes. For any later integration review alternative party compositions, hero availability, Camp XII, low HP, gamepad, pause and cancellation behavior, graphics fallback and entering from actual travel. The merchant at VIII remains independent. The demo does not change the startup path.

## Materials

The B1 texture is the unmodified B plate from the earlier preview. ImageGen produced the original composition for this project using a project game frame as the visual reference. The original PNG SHA-256 is `eb6b9440683e4a126164016b12bca5992287ca3c2e3b92b9688ae23dacb21e27`. Its previously converted WebP is reused directly. A custom mesh and spatial shader sample only the diorama, including its brass edge. The painted wizard and painted background are outside the visible area. The actual dealer and table are the project's approved 3D assets.

B2 geometry is built from original shapes plus the existing event camp_fire.gd, altar_rite.gd and relic_craft.gd. These pieces supply visuals only. No event state, narrative solver, costs or event input are invoked. Runtime texture and shader checksums are in THIRD_PARTY_ASSETS.json. Rights records describe provenance for the review. Release review remains separate.
