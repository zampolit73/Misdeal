# Dealer upper body / 13 December 2026

Original project geometry authored in code by Codex for the owner's Misdeal
3D table brief. Input is dealer_body.py in this commit and coordinates from
the V0.13a prototype. Blender 4.3.2 factory empty scene, native uncompressed
glTF exporter. The original V0.14 used no external inputs. See the V0.29 texture record below.
The GLB is a QA-only study under .gdignore, loaded from source by the preview
scene. No release approval or third-party license grant implied. Review
rights and complete distribution inventory before any runtime promotion.

body.glb SHA-256 7b98928abca7005f895c5d42ae70a0505bba86dfe6adfac470b498cdb04a5f22

Run the command in dealer_body.py from the project root for a new candidate.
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
