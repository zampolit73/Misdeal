# Squad dossier · approved open-book codex (2026-11-29)

The player selected the exact attached open-book reference, after the three
initial directions and the subsequent Chronicle/Codex variants. See
[approved reference](approved_reference.webp). Use it as composition guidance,
**not** as a full-screen UI screenshot or a source of hardcoded values.

## Implementation

- Original D413 role portraits, thumbnails, D414 stat glyphs, and reusable
  gilded frame art. No role design or portraits regenerated.
- Blank leather-bound open-book painting, 1280×720, behind actual Godot
  Controls. Horizontal tabs, left-page hero information and effective/base
  stats (including current/max HP), right-page three progression diamonds and
  three relic medallions with actual item icons and hover detail. Lists scroll
  to expose all additional text and relics. Real party footer, including party
  bonuses, solo/duo modifiers and enemy penalties, scars/debt.
- Existing role buttons, 1/2/3, Tab/Escape/X, tooltips and RunState calculation,
  acquisition, combat and saves unchanged. Prior D413/D414 presentation if
  the book asset cannot load. No new rendering/gameplay dependencies.
- Contemporary registered relics use existing reliquary glyphs when the old
  four-item artwork catalog has no entry.

## Source and rights review

Original user-approved reference is the ChatGPT-generated Misdeal concept
supplied back by the player (SHA-256 `87a4dcecebea16a3fb82d2b3a446d98a354c404eb4ad9419e57488a483bee745`). The runtime book
is a reference-guided ImageGen edit from this exact project concept
(source generated PNG SHA-256 `d0efed64e3635b13f8f162f5c730e39de77584b2422883043dc5447bfbe3efe7`): remove every heading, number,
portrait, tab, slot and UI label; preserve the open red leather codex, gilt
edge, page fold, unobtrusive dark page material and candlelit table. No
external art or font imported. Both sources were reduced to 1280×720 WebP
(runtime quality 92, reference quality 88; Lanczos). Reference is QA-only;
registered runtime art is text-free. The project-only origin, user design
selection and source hashes are documented; this is not certification of
exclusive copyright or clearance for release. Historical reference and
generation tool terms review remain outstanding under LICENSE_POLICY.

## Verification

Godot 4.7.2 actual `squad_status.tscn` and unchanged existing UI helpers
loaded in an isolated fixture; representative RunState data substituted for
the full campaign. Existing real D413 thumbnails, decorations, icon kit and
relic atlas used; HD primary portraits exceeded connector download limits so
only the fixture used the thumbnail as substitute. Production references
unchanged. 580 checks across 12 selected-role/state contexts plus shortcuts: zero failures. Missing book fallback also tested separately. Checks cover joined/unplayed/lost, wounded, extra stats, real old
and new relic artwork, filled progression, button/keyboard switches, geometry
and text bounds, and closing. No full project checkout/history or graphical
display available in this session; a native F5 visual review and full license
inventory still required. Inventory attempted; unavailable pinned baseline in
local partial checkout prevented the complete run. New asset hashes and
registry evidence checked separately. No release signoff.

Player check: `git pull`, F5 → Отряд; review the actual 1280×720 composition,
select all three heroes, and inspect a recruited hero with development/relics.
