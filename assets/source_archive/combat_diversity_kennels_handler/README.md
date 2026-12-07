# Guard Kennels — original B handler 25-pose candidate

2026-12-07, exact original ChatGPT image-generation output `handler_b_master.png` (1374×1145 RGBA). [Exact prompt](prompt.txt); [source/export hashes and crop bounds](export.json). References at base 0fe977a13b0100b4c0c1ccaa209b9a64a0310d42:

- `assets/source_archive/combat_diversity_kennels_roles/abc_concepts.webp` decoded to PNG, SHA-256 651b66a2708822f40fc01dd28e37d5e97bdf216222c41c44eb27275385acd24b; central B candidate (not owner-approved).
- `assets/pixel/units/enemy_visual_polish/bone_bailiff.webp.b64` decoded to PNG, SHA-256 549bb3314dfc91f91fea8931fa90a0e8e44c1958ccc747e45d743b94deaee9e6; only pixel style and atlas convention, not copied parts.

Source preserved unchanged. 25 separate full-body drawings, four idle (last with raised command chain), six walk, six ordinary cudgel strike, three hit, six death and five blank cells. Exact alpha-free horizontal gap x934..962 on row 2 (zero-based) separates the protruding strike baton from the next figure. Export split x948 captures the full weapon; all cells share one nominal scale 82/229, nearest-neighbor and y=92 floor with binary material alpha threshold 128. No paint or synthetic pose. Reproduce with `python tools/art/pack_kennels_handler_b.py`; lossless 576×480 runtime gallery atlas in `assets/pixel/units/qa_combat_diversity_kennels/handler_b.webp.b64`. Developer provenance only; unapproved visual candidate, no battle integration or commercial rights clearance.
