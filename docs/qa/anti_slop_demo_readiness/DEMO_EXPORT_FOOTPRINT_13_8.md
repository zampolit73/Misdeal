# 13.8 — Internal Godot export footprint / raw-art blocker

Tested source revision `f1021af6119de9a2e07d8e52ca4f2b168e0ce314`, Linux editor Godot 4.7.2 stable official ed1daf0bf. Both data ZIPs were made by the real installed engine in a disposable checkout. They are not published, are not Windows executables and do not establish a release-ready dependency closure.

[Evidence ledger](export_footprint138.json). [Full-history rights run 47576193015](https://github.com/zampolit73/Misdeal/actions/runs/47576193015): artifact ZIP hash independently matches published digest; seven retained files verified. DEV exit 0 (768 changed, 768 registered, 8 warnings, 0 errors); RELEASE exit 1 (10 errors). No legacy status, audit-complete flag or release-evidence fields changed. This experiment is not export exclusion proof for a final player package.

## Data export findings

| Actual measurement | All resources (A) | Diagnostic candidate (B) |
|---|---:|---:|
| Data ZIP bytes | 1,220,014,335 | 667,185,980 |
| ZIP members | 6,451 | 4,953 |
| Tracked raw text candidates directly included | 126/380 | 380/380 |
| Source exclusions | none | GUT, tests, docs, source archive |
| GUT attributed members | 275 | 0 |
| Docs attributed members | 1,200 | 0 |
| Source archive attributed members | 97 | 0 |
| Tests attributed members | 180 | 0 |

Both ZIP CRCs verified; all 380 candidate raw files match the checked-out source SHA-256. Actual imported/resource remaps were resolved from each ZIP, not guessed from filenames. No dangling observed remap targets; two unattributed engine caches in each. The size reduction is 45.3% for **data ZIP only**, despite recovering 254 omitted raw text files. The 1002 attributed developer-route members and six ambience members are still present in both. Do not exclude all dev code indiscriminately: actual production `scripts/campaign/act2_campaign.gd` extends `scripts/dev/act2_campaign_handoff_preview.gd`, and SoundDirector preloads `scripts/dev/d377_live_audio_probe.gd`. D374 quiet-first remains binding.

## Reproduced pack-only FileAccess defect

Opened both ZIPs with installed Godot's `--main-pack` in an otherwise empty working directory, with an external SceneTree probe and separate temporary profiles. The nine exact paths and raw hashes / decoded texture sizes are in the ledger. Five .b64/.txt inputs (arena, Knight atlas, split atlas, Jack, offer-frame source) were physically absent in A, restored exactly in B. Memory JSON was present in both. Two source PNGs (Batch 02 Blood Ledger base / bone pigeon) were available only through ResourceLoader as imported textures, not through the actual raw FileAccess calls. Act II mill plate under an ignored directory was absent through both APIs in both ZIPs. This is a pack dependency issue, not evidence of wrong art. Merely adding a PNG glob does not restore an imported original or the resource below .gdignore (verified with a tiny actual engine fixture).

In an independent tiny project, a locally authored EditorExportPlugin using `add_file(original_res_path, FileAccess.get_file_as_bytes(original_res_path), false)` restored both the imported PNG's exact original bytes alongside its normal import and the .gdignore PNG. The same pack-only probes and ZIP byte comparison verified the originals. This is a mechanism test **only**, not yet an integrated Misdeal fix. Next derive a precise runtime raw-file manifest from live loaders, dynamic manifests and F6 compatibility, preserve exact approved bytes, test a third internal candidate against all raw paths including actual Travel and hero flows, then isolate developer-only routes separately. Do not bypass the release rights gate.

## Reproduction

Internal-only [workflow](../../../.github/workflows/demo-export-footprint.yml) invokes the existing pinned Godot installer, runs the six analyzer tests, imports a clean disposable checkout, temporarily copies the two diagnostic profiles from scripts/ci, makes both ZIPs outside the tree, validates all CRC/member inventory, raw SHA and nine engine probe results. Uploads only reports/logs/preset text, and deletes both data packs. The real local A/B experiment used the same profiles and equivalent commands; the new workflow run still needs verification. No tracked active export_presets.cfg or packaging/release workflow added. Godot documents the data-only `--export-pack` route in [exporting packs](https://docs.godotengine.org/en/stable/tutorials/export/exporting_pcks.html).

Local import also reported GUT network/version check failure, three corrupt historical QA comparison WebPs and one concept JPG (exact errors in ledger), and A reported one object-script error. Neither B export nor either pack probe logged script errors. These are not silently discarded or treated as clean full game runtime. Actual F5 and packed campaign must still be tested; no Windows template/executable tested. The local Linux editor exposes 19 license texts / 102 copyright components; this is not the actual Windows export template's license bundle. No strict release evidence field was set.
