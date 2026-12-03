# Documentation Optimization 1.0 — audit

The baseline was GitHub `main` at [`c8f51160`](https://github.com/zampolit73/Misdeal/commit/c8f5116041317016c5ef0d6684fd56f617f07fa1). The inventory includes all tracked Markdown, including QA, art provenance and vendor notices. Byte counts use UTF-8 Git contents. Lines count physical Markdown lines, including headings and blank lines. These are size measurements; model tokenization varies.

## Required reading

The startup set is the same five files named by the project instructions: AGENTS, Concept, Project State, Roadmap and Decisions. It decreased from **602,142 to 14,270 bytes (−97.6%)**, and from **3,081 to 78 lines**. Handoff is the next-action entry. Index and specialist documents are available on demand.

| Core document | Bytes before | Bytes after | Lines before | Lines after |
| --- | ---: | ---: | ---: | ---: |
| AGENTS | 10,287 | 2,848 | 61 | 21 |
| Concept | 3,209 | 1,788 | 44 | 11 |
| Project State | 177,786 | 3,455 | 750 | 20 |
| Roadmap | 52,709 | 2,273 | 478 | 10 |
| Decisions | 358,151 | 3,906 | 1,748 | 16 |
| Handoff | 154,474 | 3,951 | 670 | 28 |
| Index | 25,039 | 2,862 | 223 | 31 |
| Changelog | 383,502 | 1,209 | 3,103 | 15 |
| README | 2,063 | 1,000 | 23 | 13 |
| **All nine** | **1,167,220** | **23,292** | **7,100** | **165** |

## Repository inventory

| Markdown group | Files before → after | UTF-8 bytes before → after |
| --- | ---: | ---: |
| Core above | 9 → 9 | 1,167,220 → 23,292 |
| Archived snapshots and navigation | 20 → 33 | 2,769,378 → 4,036,973 |
| QA reports and capture readmes | 140 → 140 | 602,964 → 603,101 |
| Specialist docs outside QA and archive | 295 → 295 | 1,978,120 → 1,979,046 |
| Art provenance and asset notes | 46 → 46 | 191,584 → 191,584 |
| Repo skill, licensing and vendor notes | 4 → 4 | 29,448 → 29,448 |
| **Total** | **514 → 527** | **6,738,714 → 6,863,444** |

Sixteen distinct paragraphs over 120 characters repeated verbatim across the old core files. The larger overlap was chronological: the same delivery, result and next action appeared in State, Roadmap, Handoff, Decisions and Changelog. The current guides point to the document that owns the fact. Dated QA reports, standalone D-series records, asset provenance and the exact original core files remain available through the [snapshot](SNAPSHOT.md) and [archive index](../README.md).

## Findings and verification

- Act I's 36/45 in the October README and the 40/45 reference in the old index were historical. [RunState](../../../scripts/core/run_state.gd) registers 45 ordinary Act I IDs with separate XIII. The Act II run uses a 12-resolution target, a separate Gart XIII and a 45-card catalog. [Act II run](../../../scripts/core/act2_southern_road_run.gd).
- Act II documents that referred to F6-only transition predate live campaign support. The concept brief and isolated F6 report now label their original scope and link to the current [v4 contract](../../qa/act2_gateway_handoff/CAMPAIGN_SAVE_V4.md). [Save service](../../../scripts/core/run_save_service.gd) · [Continue entry](../../../scripts/main.gd).
- Current decisions include the two-card Fate Spread, D143/D167/D168 content gates, D238 batch animation, per-screen DS3, save/Travel contracts and rights clearance. The snapshot retains scoped approvals and histories such as the retired D390 pilot and Blood Ledger's removed tabletop receipt. The [decision index](../DECISION_INDEX.md) covers 411 original IDs and 659 destinations.
- Markdown link audit checked local file, directory and heading targets, including image links and archived decisions. The baseline had 445 broken references among 2,674 local links, predominantly from the three older snapshot sets. The final tree has **zero unresolved targets** across 3,529 local references. Historical text in all nine preserved texts matches the source after masking relative link destinations.
- The [latest runtime baseline](../../PROJECT_STATE.md) and [Handoff](../../HANDOFF.md) retain the existing P0 investigation history, Travel Batch 03 capture issue and required native and distribution checks. The scoped diff contains Markdown only. Godot runtime, GUT and player acceptance were outside this documentation verification.
