# Dealer upper body / 13 December 2026

Original project geometry authored in code by Codex for the owner's Misdeal
3D table brief. Input is dealer_body.py in this commit and coordinates from
the V0.13a prototype. Blender 4.3.2 factory empty scene, native uncompressed
glTF exporter. No external models, textures, templates or online generation.
The GLB is a QA-only study under .gdignore, loaded from source by the preview
scene. No release approval or third-party license grant implied. Review
rights and complete distribution inventory before any runtime promotion.

body.glb SHA-256 d0b850633bab1d87bfe42e31a6a8deecd202e4ae2b482c0f3155fa59d57cb9cc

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
