# Internal Windows package review · 29 December 2026

## Scope

Evidence for exclusions of legacy-gut and legacy-gut-fonts in the internal x64 profile. Recheck for each revision and any other export profile. This document does not certify a distribution package, source redistribution, or any media license. Keep release.package_review_report empty until actual release inputs, notices, QA content and distribution scope have been reviewed.

- [First inspection, compiled scripts and text scenes](https://github.com/zampolit73/Misdeal/actions/runs/52456735799) checked the external PCK index, 982 raw files and native boot. No addon, GUT font or test directory entry appeared in the package scan.
- [Package audit at 265b840](https://github.com/zampolit73/Misdeal/actions/runs/52456966367) read all 6,086 PCK records. The report recorded the EXE and PCK hashes, index paths, and hashes of 15 notice files staged beside them. The script rejects GUT, its imported font and icon names, the temporary export plugin, original archive paths and tests. The root test preferences file was still included in that diagnostic revision. Subsequent checks also remove that file from the disposable export and reject it if present. The normal development configuration is retained.
- The four Liberation Serif faces have independent OFL documentation. The disabled castle and ossuary recordings are in the pack, so D373 credits must ship. GUT and its font sources are still in the development repository. Player exclusion does not settle their separate source obligations.

## Reproduction

Run Internal Windows x64 export on the commit in question. Read internal-package.json in internal-win64-manifest for that SHA. It lists notice paths and SHA-256 next to Misdeal.exe and Misdeal.pck, and every indexed PCK path. The versioned engine texts are copied intact, together with the credits, license files and provenance ledgers. Only the inspection result leaves the runner. The EXE and pack are discarded.

The 265b840 baseline comparison found 966 exact paths, 334 import or remap paths and 765 paths without a direct name match. The last group can include embedded or transformed data. Review all three groups before release. Source tools, QA-only scenes and disabled audio require a separate content decision for a commercial preset. Run Distribution rights preflight to obtain tracked-inventory.json with baseline and current Git blob identities plus SHA-256 for resource candidates. The 2,065 unmatched baseline paths include 1,287 pixel resources, 555 QA files and 144 source archive files. Counts are specific to this revision. File names alone cannot establish authorship, source permissions or absence from a compiled product.

## Editor shutdown

With GUT enabled, the prior Windows export reported 159 resources in use at exit. In [the plugin-only isolation](https://github.com/zampolit73/Misdeal/actions/runs/52455297110) there were 127. [Changing script serialization](https://github.com/zampolit73/Misdeal/actions/runs/52456006163) did not remove them. Verbose output named scene-related scripts, fonts, textures and shaders. Keeping text scenes and resources while compiling scripts avoided those diagnostic messages in the tested export. This is a build-path fix, not a general claim about memory usage during gameplay. Do not restore a warning exception. Verify import, export, package media and boot separately.

## Follow-up at e526965e6997015c0f527aaa2ee0905baa128dbe

[Inventory](https://github.com/zampolit73/Misdeal/actions/runs/52465830534) and [Windows export](https://github.com/zampolit73/Misdeal/actions/runs/52465830399) were compared at the same revision. Of 6,138 entries, the old export included six tools records (four internal JSON files and a QA baking script with remap), the source registry, 834 scripts/dev entries and 240 scenes/dev entries. Keep these internal. The follow-up export disallows tools and the root registry, filters dev code by explicit path and global class references and verifies the entire staged directory, including nested binaries. SoundDirector preloads d377_live_audio_probe.gd. Do not delete that script from the project. Dynamic paths, scene trial branches and QA media need a player review before distribution. The filter only affects the disposable runner.

### Historical inventory

The two old audio groups, twelve synthesized samples and 24 shaders have separate evidence in the [December register](december-rights.md). Removing those 36 newly classified files from the old 2,065 leaves these review sets at this snapshot.

| Paths | Count | Evidence required |
|---|---:|---|
| assets/art, assets/story and assets/pixel with a package path or import | 1,264 | 8 early art files, 27 story files and 1,229 other pixel files. Link masters to authors, authoring terms and input permissions. Start with card_back.webp, table_background.webp, wizard_portrait.webp and five unit images in assets/art. |
| docs | 564 | QA captures and galleries. No direct pack record. Check underlying art when reusing captures. |
| assets/source_archive | 144 | No direct pack record. Keep receipts and verify referenced inputs to derivative work. |
| assets/pixel with no direct match and assets/concepts | 57 | 55 pixel resources and two concept references. Absence of a matching filename does not clear derived work. |

The new internal-package.json records the revised counts and retained dev paths. Cross-check the three baseline_matches lists with tracked-inventory.json by revision and path for SHA-256. The two reports cover a diagnostic export. Do not use them as sign-off for an unreviewed player build.
