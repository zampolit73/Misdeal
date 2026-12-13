# Dealer upper body / 13 December 2026

Original project geometry authored in code by Codex for the owner's Misdeal
3D table brief. Input is dealer_body.py in this commit and coordinates from
the V0.13a prototype. Blender 4.3.2 factory empty scene, native uncompressed
glTF exporter. No external models, textures, templates or online generation.
The GLB is a QA-only study under .gdignore, loaded from source by the preview
scene. No release approval or third-party license grant implied. Review
rights and complete distribution inventory before any runtime promotion.

body.glb SHA-256 890bcef317a1f77d44678eec7d366290d8b5fb3beb47dd8f8280d2496481c18a

Run the command in dealer_body.py from the project root for a new candidate.
Recheck geometry, material appearance and digest before replacing this revision.

V0.13a comparison shader scripts/qa/dealer_velvet.gdshader was authored
directly in Godot's spatial shader language for the same project in
dc9b221. It uses only UV arithmetic and numeric color constants. No
external source, textures, imported templates or dependencies.

V0.15 (14 December 2026) adds original scripted facial topology, cowl and shoulder folds on the same rig. The shader samples the existing C crop of assets/pixel/table/d416_clean_center/table_clean.webp at runtime. No new image or external resource is embedded in the GLB.
