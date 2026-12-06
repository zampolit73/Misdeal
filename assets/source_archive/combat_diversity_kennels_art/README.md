# Guard Kennels original arena review — Combat Diversity 1.7

Three project-generated arena candidates recovered from the interrupted 2026-12-06/07 session. Original source files are preserved as pixel-identical lossless RGB WebP masters. These are independent new compositions, not edits to an approved arena. No final choice, new enemy art or campaign promotion.

The original exact text of the generation prompts was not present in the recovered working files; the brief below is reconstructed from the recovered original output, reference thumbnails and prior 1.6 context, **not** a verbatim generation prompt.

## Reconstructed brief and reference provenance

Act I of Misdeal: dark-fantasy fortress kennels, same stationary slightly downward 16:9 tactical camera as the existing castle arenas, warm torchlight over weathered stone/iron, restrained muted gray/brown, no baked actors, text or UI. Large clear level combat strip across the screen; doors, cages and other scenery sit behind the physical actor floor. Distinct alternatives:

- A: vaulted indoor stone kennels, arched individual barred cells, ochre torches.
- B: roofed outdoor kennel row inside the fortress guard courtyard, timber awning and iron pens.
- C: ruined kennels with a large breach to the outside, damaged masonry and barred cages.

Recovered reference thumbnails: `kenref_crypt.jpg`, `kenref_iron_wall.jpg` (local temporary files); their apparent project references are these existing approved plates, exact SHA-256 on the checked base:
- `assets/pixel/battle/arenas/arena_redraw_v2/crypt.webp` — `2166d0f96ff1159a31af8e4155f76b79fe6bff748d1b68a15edf2fc6ebe69cc5`.
- `assets/pixel/battle/arenas/arena_redraw_v2/iron_wall.webp` — `b1ce3b2f46641f06172b84e979d5c2ec7c0bf53da98bbc24c132b670b62a7a88`.

Recovered generated OpenAI output and local image/crop receipt; no new third-party source was found in the recovered assets. Development provenance only. Exact prompt/reference-input log is incomplete; this is not independent commercial rights clearance, verified tool terms or a release authorization. Retain existing strict rights gate.

## Technical receipt

All three 1672×941 RGB originals decoded and pixel hashes rechecked; original pixel-identical full masters and 1280×720 lossless RGB WebP crops rechecked against the recorded crop (4,2,1668,938) and LANCZOS resize.

```json
[
  {
    "variant": "a",
    "original_file": "exec-0e9cc828-e27d-404c-b598-f659bfda5254.png",
    "original_size": [
      1672,
      941
    ],
    "original_png_sha256": "352238cbed356565da4f4e4115bb8fecdeadfa8c11db38ff6b2599f76e89e1a5",
    "original_pixel_sha256": "6ac7253c12d30ac2590ddf830380d41bc2fb1ba49ed2602333b29d0dceb2bb4a",
    "master": "assets/source_archive/combat_diversity_kennels_art/a_master.webp",
    "master_sha256": "8a73253ca0d2e6040e342b219f1a2d8639fe374e566be04435a76e16c255dd0e",
    "master_git_sha": "e43fd2652901eca958e90ae1d203c7e215540212",
    "master_bytes": 1702118,
    "crop_box": [
      4,
      2,
      1668,
      938
    ],
    "runtime": "assets/pixel/battle/arenas/qa_combat_diversity_kennels/a.webp",
    "runtime_sha256": "7e402ae70524f1200820079288866eecd5c4f608bba727a684060f33e5541929",
    "runtime_git_sha": "bafe0aa6e2371bd6d22b0fba763e54d4ad8b5e41",
    "runtime_bytes": 1041828,
    "runtime_size": [
      1280,
      720
    ]
  },
  {
    "variant": "b",
    "original_file": "exec-df9d3336-08b8-414f-a934-510593faf9f2.png",
    "original_size": [
      1672,
      941
    ],
    "original_png_sha256": "bb6c68f279515fcb65f0eb1a5617f158a5368fa5dfc5424dd9633e9d8751da84",
    "original_pixel_sha256": "4317400363472b307e7c487b8462883cd25460720e3bdd1318b7ccf4829674c6",
    "master": "assets/source_archive/combat_diversity_kennels_art/b_master.webp",
    "master_sha256": "43157187b95ed23c1b7d4ebc291d883a4cabb3b4a4ee6f05c698bdc24c0345a8",
    "master_git_sha": "46b8f4d98e52a210afb456da81bfd403b5ab90e2",
    "master_bytes": 1658992,
    "crop_box": [
      4,
      2,
      1668,
      938
    ],
    "runtime": "assets/pixel/battle/arenas/qa_combat_diversity_kennels/b.webp",
    "runtime_sha256": "1577a566b93a46172f80be1579149f91dc4eb7bb82a5a0caf9208f2c6b279533",
    "runtime_git_sha": "2fb6fd8d28ffdbda759acbc4ea568760c4b58554",
    "runtime_bytes": 1025056,
    "runtime_size": [
      1280,
      720
    ]
  },
  {
    "variant": "c",
    "original_file": "exec-c520ed66-cf0b-4aba-bd0c-78cdfe73eddd.png",
    "original_size": [
      1672,
      941
    ],
    "original_png_sha256": "fab5fcf81df9957972957a3e1e536686f29cbfcdc347c11b36ebda6d4b4a7059",
    "original_pixel_sha256": "203197e264c556184eb13962c687bd1ef8ec32e8008a78df540c022e9338c458",
    "master": "assets/source_archive/combat_diversity_kennels_art/c_master.webp",
    "master_sha256": "00a54f71273edadf96278b96a2f993d07383fd9e05d27c0785956a515ce8eb66",
    "master_git_sha": "c4a47ec1bc4ac9ad97e72d0d41953268ed2002c0",
    "master_bytes": 1736940,
    "crop_box": [
      4,
      2,
      1668,
      938
    ],
    "runtime": "assets/pixel/battle/arenas/qa_combat_diversity_kennels/c.webp",
    "runtime_sha256": "3337bad574bf66bb8f56fd59b4a9970620fbf8c3c78f2aac68e08f00eca67188",
    "runtime_git_sha": "f1e35c2be731f311de3408a289130696e2cf4976",
    "runtime_bytes": 1063384,
    "runtime_size": [
      1280,
      720
    ]
  }
]
```
