# Guard Kennels — original B hound 25-pose candidate

2026-12-07. Exact ChatGPT image-generation output `hound_b_master.png` (1374×1145 RGBA, 6×5 equal 229px cells). See [exact prompt](prompt.txt), [source/export hashes and cell bounds](export.json). Internal references at base f5c158e5ef2869c1d8b94ccc44378157037de144:

- `assets/source_archive/combat_diversity_kennels_roles/abc_concepts.webp` decoded as PNG, SHA-256 of source WebP 651b66a2708822f40fc01dd28e37d5e97bdf216222c41c44eb27275385acd24b (central B original, not approved).
- `assets/pixel/units/enemy_visual_polish/bone_bailiff.webp.b64` decoded as PNG, source SHA-256 549bb3314dfc91f91fea8931fa90a0e8e44c1958ccc747e45d743b94deaee9e6 for pixel density and atlas convention only.

The original is preserved. The technical export thresholds weak alpha at 128, scales all original cells from 229 to 92 with nearest-neighbor, holds source x registration and aligns the last material pixel to y=92. No synthetic poses, morphology, individual resizing, or parts copied from existing enemies. Reproducible: `python tools/art/pack_kennels_hound_b.py`. The 576×480 lossless encoded atlas is in `assets/pixel/units/qa_combat_diversity_kennels/hound_b.webp.b64`. Source-only files excluded from Godot import. New runtime export loaded only by the isolated F6 gallery. This is a candidate; no owner choice, native battle approval, or independent commercial rights clearance.
