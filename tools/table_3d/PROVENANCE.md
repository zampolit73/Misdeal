# Dealer upper body / 13 December 2026

Misdeal QA character built by Codex from the owner's table brief and V0.13a coordinates. The original V0.14 used no external inputs. The current V0.35 uses CC0 MakeHuman anatomy and original project inputs. See V0.29 for the textures and V0.31 for the source mesh record and licenses. Blender 4.3.2, native uncompressed glTF export.
The GLB is a QA-only study under .gdignore, loaded from source by the preview
scene. No release approval or third-party license grant implied. Review
rights and complete distribution inventory before any runtime promotion.

body.glb SHA-256 0362d2213991c2006141fcc620e44aeba4d69f837c20786ef07b3c27f6fc58a7

Run dealer_body.py followed by bake_dealer_light.py from the project root for a new candidate.
Recheck geometry, material appearance and digest before replacing this revision.

V0.13a comparison shader scripts/qa/dealer_velvet.gdshader was authored
directly in Godot's spatial shader language for the same project in
dc9b221. It uses only UV arithmetic and numeric color constants. No
external source, textures, imported templates or dependencies.

V0.15 (14 December 2026) adds original scripted facial topology, cowl and shoulder folds on the same rig. The shader samples the existing C crop of assets/pixel/table/d416_clean_center/table_clean.webp at runtime. No new image or external resource is embedded in the GLB.

V0.21 updates the original procedural cowl, mantle, visage and hand geometry with the same rig and no external inputs.

V0.22 replaces projected portrait shading on the QA rig with original procedural geometry and materials. No external assets. The UVs encode model coordinates for hood shading.

V0.23 extends the project-authored procedural rig with six facial bones and layered beard strands. No new external inputs.

V0.24 uses 25 bones, ten skinned meshes, 75,536 triangles. Original articulated jewelry and nails. Godot samples D416 table_clean.webp for the beard, moustache and sleeve fabric. No external assets.

V0.25 uses 25 bones, ten skinned meshes and 77,316 triangles. Original remeshed hands, rest-space skin UVs, faceted garnets and fitted nails. Sleeve embroidery is procedural. No new external inputs. Windows smoke checks the pinned model digest in an isolated PCK.

V0.26 uses 25 bones, ten skinned meshes and 72,652 triangles. Original gathered sleeves sampled at the cubic spline limit, altered finger proportions and knuckles, and procedural cuff embroidery. No new external inputs. The earlier 121,036 triangle study at d05f220 is for comparison only.

V0.27 uses 25 bones, ten skinned meshes and 89,038 triangles. Original digital sections, fitted plates, stepped bands, garnet claws, brow wisps, split beard strands, collar and hood detail. No new external inputs. Godot still uses the D416 brushwork for the face and costume.

V0.28 uses 25 bones, ten skinned meshes and 89,550 triangles. The procedural hand arch and projected nail plates use only the existing palm geometry. HandRest is the sole UV map on each hand. The stage uses the original D416 tabletop region with a view-dependent candle reflection. No new external assets.


## V0.29 — 2026-12-15

The owner requested a more lifelike original Misdeal dealer for the 3D table. The comparison with GTA VI concerns fidelity only. No borrowed models, scans, characters, screenshots, brands or reference photos. The generator in this directory defines the head, lids, brow, mouth, guided whiskers, shared skinned body and costume in Blender 4.3.2. The GLB contains 102,504 triangles, 25 bones and 10 skinned mesh nodes. The two embedded JPEG textures (quality 92) are derived from these unchanged source files.

Two original OpenAI ImageGen outputs generated in this work session for Misdeal from text only. Creation briefs in English, summarized for reproducibility:

- face.png (1024 × 1536) — frontal, evenly illuminated skin of a fictional weathered 68-year-old Mediterranean man, amber eyes, grey hair and beard, for projecting colour onto a character. SHA-256 cbbda5af5fbbd03c826bfbf3c38b6c9e2d17065590cd5e62f4639c73435a9dc2
- brocade.png (1254 × 1254) — square black charcoal woven brocade with thorn and acanthus ornament, aged garnet thread. SHA-256 97c4831869ebf5abc39abf148350bc5211e6700db0ae8eaf694ab49b954fa269

Project inputs generated directly for this commission. No third-party credits introduced. The clothing shader also retains the existing D416 sample on the sleeves. The face now uses a dedicated UV map and rest-space shading coordinates. Blender's extra fine fibers stay outside the runtime GLB. Compare and approve the actual game separately.

The registry verifies project origin and file integrity for the QA study. Keep authoring inputs under .gdignore. This is not distribution clearance or an assertion of exclusive rights. Retain the generation history, review the applicable OpenAI output terms, reference record and player package before release.

## V0.30 — 2026-12-15

The owner requested a closer level of detail across the costume. The revised seated rig has 137,468 triangles, ten skinned meshes and 25 bones. New relief, sleeve gathers, tailored seams, metal fasteners, links, nail and knuckle adjustments, and the embroidered repeat are original project work by Codex in Blender 4.3.2. No new third-party media, scans, models, packages or generated image inputs. The two original V0.29 source maps above remain unchanged.

dealer_body.py runs dealer_regalia.py in the same Blender process. The latter constructs the repeating 1024 × 512 Thorn embroidery material from cubic strokes, reflected thread patterns, rails and deterministic wear using Blender's bundled NumPy. It creates fitted welt meshes, two garnet clasps and two strings of 35 and 39 individually modeled links. No material needs an external disk path at runtime. The embedded embroidery JPEG in this GLB has SHA-256 194a86dc08b12ad0605644bf90cc2fc913d9ccc9ba0c34c4fda1eb3c2d00ec4a.

The new shader reads the trim and brocade from the GLB and still samples the existing sleeve reference from D416. Image provenance, QA scope and release limitations from V0.29 still apply. The packed Blender studio uses its own lights and extra fibers.

## V0.31 — 2026-12-15

The owner requested a hybrid anatomical rebuild while preserving the original seated wizard and 2D fallback. Source revision [MakeHuman a8bc2d54ff0ac92e78ff71431b1023eda42bf482](https://github.com/makehumancommunity/makehuman/tree/a8bc2d54ff0ac92e78ff71431b1023eda42bf482) with [license split](../../licenses/makehuman-hm08/LICENSE.md) and [CC0 asset license](../../licenses/makehuman-hm08/LICENSE.ASSETS.md) archived from that revision. Checked the headers of both inputs, their Git object hashes and the asset license. Rights holders listed at release were Data Collection AB, Joel Palmius and Jonas Hauquier. Original target by Manuel Bastioni, copyright transferred in 2016. No MakeHuman engine, plugins, third-party textures or external scripts are shipped.

Source paths within makehuman/data and exact SHA-256 digests

- 3dobjs/base.obj — 8e761e6624b8f54536409135d1636da63b32486a90d4897f84e121d144f6fb4c
- targets/macrodetails/caucasian-male-old.target — b0d2b1d58cba0358af59833740e70229265f7da1c20a11240f4123b7192cfd6d
- Derived hm08.json — 34d61de9a245887e96ce47a74bf3f4c000692ebd5a569d018d12035a5dda7702

Run `python tools/table_3d/extract.py /path/to/makehuman/data` only to regenerate the supplied CC0 excerpt from these exact sources. The file contains the aged head and one hand with joint centers. The Blender generator reads that excerpt locally. dealer_anatomy.py remaps facial planes, lids and expression and fits the hands through the joint centers and pad constraints. dealer_cloth.py settles the sleeve cages under gravity in Blender with pinned edges before skinning. The runtime export contains the fixed drape, 162,228 triangles, the existing 25-bone rig and three embedded images. No new game dependency. Project-authored costume and characters, V0.29 face and brocade sources, QA scope, generation terms and distribution checks still apply. The CC0 grant on source data is not a grant on the combined project.

The separate studio rebuilds the thread repeat from the authored curves at 4096 × 2048. The runtime uses 1024 × 512 for the same repeat. Studio-only fibers, lighting, camera action and portable review maps are not replacements for gameplay evidence.

V0.32 (15 December 2026) keeps the V0.31 exported geometry, rig and textures.
Rebuild the intermediate GLB (SHA-256 643c5f437b6a7c1b3cd43c5cb622fd5291accf6bf407f5d062b2d0e98b835d7a) and then bake the four rest-pose visibility channels with Blender 4.3.2.

    blender -b --factory-startup -t 6 --python-exit-code 1 -P tools/table_3d/dealer_body.py -- raw.glb
    blender -b --factory-startup -t 6 --python-exit-code 1 -P tools/table_3d/bake_dealer_light.py -- raw.glb tools/table_3d/body.glb

The normalized COLOR_0 values on 20 surfaces encode ambient visibility, candle key,
window rim and table bounce. They are data for the QA shaders, not vertex paint
or material opacity. Do not use a stock glTF viewer as a lighting reference.
No external light maps or additional upstream assets were used.

V0.33 (15 December 2026) retains the CC0 anatomical source, 25 joints,
costume patterns and embedded project maps from V0.32. The original
Misdeal work in dealer_body.py adds 656 skinned, tapered strips for the beard,
moustache, cheek hair and eyebrows. The new Filament material reads strand
pigment and root-to-tip information from UV0, without an extra texture.
Keratin UV0 on the ten nail plates follows the nail growth direction. The
palm fit in dealer_anatomy.py rounds the thumbs, adjusts the joints and
spreads the fingertips past the rings. No new external input or license.
Use the same two commands as V0.32 with these updated scripts.
The raw GLB SHA-256 is f46421814e14de80e249ce04c88cd65fa285b89ec7862b67aa6dc9b7775b77fe.
The baked result is the pinned body.glb at the top of this record.
The V0.32 baked SHA-256 was 166d9434548fda7357d6a1c4fa2977109edd1f210670b253dda7660a8ff866ad.

## V0.35 — 2026-12-15

New project-authored garment geometry in dealer_mantle.py. The open hood is cut
around the face and follows the head, with a folded wine lining and twin tails.
Two pairs of fitted shoulder panels carry garnet pins. The new 1024 × 512
lozenge repeat in dealer_regalia.py uses analytic thread profiles. It replaces
the floral repeat and double chain in the current export. The studio rebuilds
the same motif at 4096 × 2048. No new external inputs or runtime dependencies.
Existing CC0 excerpt, project maps, QA and licensing limits still apply.

Blender 4.3.2, same two commands as V0.32. The rig still has 25 joints and
10 mesh nodes. The export contains 180,120 triangles and 20 visibility surfaces.

- V0.34 baseline GLB SHA-256 26399a09a94e7a737413a3e992db5f8b4b169a3f02ba123eb393236dfb10249b
- Raw GLB SHA-256 b7104cd2f668e88b78a86c81ea0fd82ab0f33ca889d594e373823ca50e06bc84
- Baked GLB SHA-256 0362d2213991c2006141fcc620e44aeba4d69f837c20786ef07b3c27f6fc58a7
- Embedded Thorn embroidery JPEG SHA-256 00debe290fc9027f667e475c3c6c102de928352c67f2464a6a78c9232bdfc8f4

## Table 3D folios 0.48 · 16 December 2026

The owner requested real relief and higher model detail on the two interactive books. The references were the existing Misdeal 0.47 bindings in the west case and the supplied Godot comparison. The shield, three bosses, compass and seal retain their existing roles. Codex authored the geometry and shading directly in GDScript for this project. No reference pixels, external artwork, third-party mesh, stock texture, scanned material, generated picture or embedded tool asset enters these books.

The [model and offline baker](https://github.com/zampolit73/Misdeal/commit/c0c06a1e90e28d77e51cedb66d582e9f5730bd8a) produce `tools/table_3d/folio_contact.bin`. This is an original scalar height-horizon calculation using both unmounted bindings. Godot 4.8 stable headless on Linux computed the field. Run `godot --headless --script tools/table_3d/bake_folio_contact.gd` from the source tree, then check the digest before committing. The file is a Zstandard-compressed 1280 × 640 L8 buffer, Archive on the left and Squad on the right. Two consecutive generations using the same geometry and tool version yielded the same 495,872 bytes.

SHA-256 `7741a6288917f8b346c3b3cb3d98fa99b642ecb59bed7754f78190aa07f0a1e9`. Registered as `qa-table-folios-contact-048` in `THIRD_PARTY_ASSETS.json` for this QA scene. The software serves as an authoring tool. The file contains the computed values only. No third-party notice is added. Promotion into a release still requires project review.


## V0.59 · Portrait bindings / 17 December 2026

Supersedes the 0.48 contact field. Original Squad and Archive geometry, no external inputs. Rebuilt twice with Godot 4.8 stable on Linux using `godot --headless --script tools/table_3d/bake_folio_contact.gd`. The two runs produced identical `tools/table_3d/folio_contact.bin` (267271 bytes, SHA-256 `d57b09b20e4aeaac8f6189853feed83b22327987418a56ff48a3e44a9ff7bb7a`).


## Stone window contact field · 2026-12-20

Registered as `qa-table-stone-contacts-081`. The 2048 × 608 grayscale map `assets/qa/table_3d/stone_contacts.png` records local occlusion computed from the room mesh in `scripts/qa/table_3d_scriptorium.gd`. The offline generator `tools/qa/bake_table_contacts.gd` projects the static geometry and tests 32 hemisphere directions per hit. No reference images are sampled. SHA-256 `d4f23c82fa2ad348f2416d7d7318e624c3cd13a5b9394415ce75f65dbbe834f3`. Internal QA only.

**Keeper sculpt · 2026-12-24** Project original `keeper-cast-24`. Both hands and nail shells authored for the owner's Keeper B direction in Blender 4.3.2. No external geometry, images or fonts. The pinned dealer GLB remains unchanged. Run `blender -b --factory-startup -t 3 --python-exit-code 1 -P tools/table_3d/keeper_sculpt.py` from the repository root. Optional `-- Keeper.blend` saves editable rigged meshes. Output `scripts/qa/keeper_cast.tres` SHA-256 `0dc305bdb9c3b23ef025ceb66da1acc13f71d1eaa3adcbe7de82cc3c1497a522`. The two surfaces contain 6,066 skin and 1,690 nail vertices per hand. Mirroring, material slots, metalwork, controller and animation are supplied by dealer_hands.gd and dealer_body.gd.

**Keeper nail beds · 2026-12-24** Revision of the project-original keeper-cast-24. Blender 4.3.2, tools/table_3d/keeper_sculpt.py. No external inputs. Shared binding with side-specific geometry, normals and fold fields. Current scripts/qa/keeper_cast.tres SHA-256 `3e72eef93f40f7d0ec80fe3bde8f22ae0c0ee01dacdd7fb80e7cf6871dbc0d4e`.

**Keeper XIII · 2026-12-24** Project-original 29-piece signet from `tools/dark_forge/signet/bench.py`, Sculta 0.5.0 used externally. [Approved export](https://github.com/zampolit73/Misdeal/actions/runs/51526347134) `sculta.obj` SHA-256 `438a6469ecbea9e19e9eb20a18c3122b048a456c2df184722af62189fe763797`. Rebuild from the `forge.py signet` output with `python3 tools/dark_forge/signet/bake_keeper.py path/to/sculta.obj scripts/qa/keeper_xiii.tres`. Resource SHA-256 `37a9852f80add10ef9d48d3b81b591b2ac5ab09923602b3838bcd3ca57be6b67`. Two indexed surfaces on SettingR, 5752 triangles. No external artwork, fonts, renderer or modeling library shipped.
