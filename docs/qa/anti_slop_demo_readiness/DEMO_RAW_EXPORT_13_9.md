# 13.9 — Actual packed raw image and audio dependencies

Source: `6767269709db7270d09c82ea138fefbf342ddcdc`, Godot 4.7.2 stable official ed1daf0bf. [Machine ledger](raw_export139.json). [13.8 CI](https://github.com/zampolit73/Misdeal/actions/runs/47578416949) SUCCESS; downloaded artifact ZIP and all ten members checked (including published SHA-256, CRC, individual hashes). [Smart QA](https://github.com/zampolit73/Misdeal/actions/runs/47578416877) SUCCESS. No upgrade of release rights, QA approval or existing user decisions.

## Measured candidate

| Actual Windows-target data ZIP | 13.8 CI A | 13.8 CI B | 13.9 local C |
|---|---:|---:|---:|
| Bytes | 1,220,019,232 | 667,185,862 | 1,106,120,533 |
| Members | 6,452 | 4,953 | 5,960 |
| Original text files | 126/380 | 380/380 | 380/380 |
| Direct originals in reviewed binary manifest | not assessed | 0/1007 | 1007/1007 |

C increases the smaller B by 65.8%, but remains 9.3% smaller than measured A. The extra bytes are deliberate original-format dependency retention, including files that would otherwise exist only in imported form or be ignored by the editor. It is not a minimal release pack. All C ZIP CRCs verified; exact raw text and binary SHA-256 verified against Git HEAD blobs. No GUT, docs, tests, source archive or temporary exporter addon members. Developer routes remain because production references them.

The raw manifest selects tracked files in reviewed dynamic art families (Travel, table/card/choice/dossier), GDScript literal raw paths and resolvable filename templates, scene `webp_path` and Travel manifest references. It also includes the reviewed composed OGG family used by Travel. It reports unresolved eligible literal paths and fails on changed/empty/nonregular selected payloads. It is deliberately conservative, retains F6 references, includes some QA art inside those families and is **not** a proven exhaustive live dependency closure. Counts: 504 PNG, 471 WebP, 10 SVG, seven legacy BIN, 15 OGG; 444,307,246 bytes before ZIP compression. All 1007 were absent as original members in B.

The QA-only editor export plugin verifies each payload and uses `add_file(res_path, bytes, false)` to retain the literal original, alongside ordinary import remaps where available. The first actual image-only experiment copied 992 originals and passed ZIP/runtime checks, but its successful Act II logical run emitted twelve audio file-open errors from the existing Act II Batch 1 player. Four missing raw OGG paths: stone-step, metal, coins, cloth-hit. The final candidate includes all 15 tracked Act I OGG originals (composed filename family shared with retained Travel previews). No audio source was altered or regenerated.

## Actual mounted-pack results

Run from an empty working directory with the exported ZIP mounted via `--main-pack`, separate fresh user data, and no source tree used to resolve resources:

- 1007/1007 runtime FileAccess SHA matches, 380/380 original text members, zero CRC or exclusion failures.
- Two original PNGs decode (1280×720 and 960×768) and imported ResourceLoader textures remain available. Act II mill plate below .gdignore decodes 1280×720 directly (no imported resource expected).
- 15/15 OGG originals decode to nonzero-length streams, with corresponding imported streams available.
- Existing packed Travel II motion driver: 7588/7588 checks, 63 cases, 0 failures.
- Existing packed Act I control driver: Ranger seed 29002 baseline/assault, four of four natural victories, terminal boss victory, twelve Travel segments. Final HP 134.2, gold 55.
- Same profile, actual prior Act I victory: packed Act II natural driver seed 713, 126/126 checks, saved ending City; final terminal archive and Continue state checked by existing driver. No forced outcomes or fresh fabricated gateway.
- All final processes exited zero; no file-open, decode, or script errors. Engine shutdown warnings remain (55 / 42 ObjectDB instances on I / II); no leak fix or clean-exit certification claimed.

Headless QA uses existing gameplay drivers; not a human playthrough or native audiovisual recording and not proof every scene/role/branch works from a pack. The original image-only failure is retained in ledger to prevent treating logical victory alone as a package pass.

## Reproduction

[Internal workflow](../../../.github/workflows/demo-raw-export.yml) runs manifest/audit unit tests, installs pinned Godot 4.7.2, and invokes `bash scripts/ci/run_demo_raw_export.sh <external-output-dir>` in a clean disposable checkout with GODOT set to the absolute tested editor binary. It creates the temporary addon and preset only for export, imports, exports data, verifies isolated FileAccess + media decoding, audits ZIP, then runs the actual packed Travel and I-to-II path. Strict parser/runtime error checks and natural terminal checkpoints fail the diagnostic; known teardown-only resource-use errors are retained and separately allowed. No persistent active export preset or installed addon. Trap deletes ZIP and profiles and restores project.godot. CI uploads JSON and log text only. New run pending.

## Next

Confirm actual new CI run and independently check its text artifact. Then measure source-vs-import duplication and audit live dependency closure (especially F6/developer routes and untested conditional media), not blindly remove originals that runtime loaders use. Separately resolve teardown diagnostics, native Windows template/engine notices, human F5 playback, and full release-rights audit. Strict RELEASE remains blocked by ten errors. Do not publish an executable, data pack or change art/VFX approvals.
