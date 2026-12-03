# Knight development identity — A/B source receipt

2026-12-03 · Art Correction 8.1 source board; A/A/B explicitly accepted for Art Correction 8.2 ("давай"). Only the three selected panel exports are live; the original six-panel board remains source-only.

AS-ART-06 from Art 7.0 identified the unhelmeted blue-cloaked Knight in the three selected V2 cards. The D412 live sprite and D413 dossier show the established red cape/scarf, closed visor, dark steel and gold-edged red kite shield. Preserve V2's neutral act-independent setting and the existing upgrade mechanics. D168 requires explicit selection before integrating replacement art.

Original generated image: [knight_options_ab.png](knight_options_ab.png), 1254×1254 RGB, SHA-256 `e456f82e62979307078e70ea8f5522ca247cfc37abe4d57f58f3d99d5589b124`. Built-in ChatGPT image generation, using ONLY the original Misdeal project art at main `45644e82c0e1e3d795a863d823605936694aecac`. No external source images were supplied.

| Exact input | SHA-256 |
| --- | --- |
| `assets/pixel/ui/squad_dossier_d413/knight.webp` | `6e32838681c8b4d663c90985dfcad093e083fb79be342b34801d113e60602c0e` |
| `assets/pixel/units/hero_c3_d412_polish/knight.webp.b64` | `c5b6c6f671aefbdca320b51711d3895e5f124fa14d87fbe650aa415ca0ab627e` |
| `assets/pixel/card_unification_v1/upgrade_v2/knight_iron_oath.webp` | `22091ca77b4bd0ff78606c2654c36e9024dd52e2a1c24d10b49ea54385400191` |
| `assets/pixel/card_unification_v1/upgrade_v2/knight_executioner.webp` | `038ab24b2d5d5ab141df3a6a0f7f85a655898fc06132cff4e357f209b2d9e90d` |
| `assets/pixel/card_unification_v1/upgrade_v2/knight_cleaver.webp` | `3fbe074733fc0e9e6f0ee3e0fe83ca2726989ca95d61a22a1a51389f4f544fd8` |

Inputs supplied as a size-limited dossier JPEG (600×900), decoded 576×480 RGBA sprite, and unmodified 608×1164 stacked old card samples (top to bottom iron_oath, executioner, cleaver). The original board remains intact. At 8.1 no runtime asset changed; 8.2 integrates only the selected crops as documented below. Rights clearance remains separate from visual selection.

## Choice map

| Row / ID | A — left | B — right |
| --- | --- | --- |
| 1 / knight_iron_oath | Near bracing shot, clear shield/blade contact | Wider shield-up stance, planted feet |
| 2 / knight_executioner | Overhead committed strike | Diagonal one-handed strike |
| 3 / knight_cleaver | Side view toward two skeletal foes | Broader follow-through, two foes, visible sweep |

Source review: burgundy cape, helmet, shield and sword repeat across all six. A/A/B recommended for differentiated shield silhouette, high-to-low windup and broad horizontal follow-through; the alternatives have different framing/action, not random palette changes. B/row 2's bright arc may compete with the splash identity. Cropped weapons/partial foes are compositional; preserve primary figures and meaningful contact in final 608×388 fit. User accepted the recommended A/A/B on 2026-12-03 after seeing the board. Board boundaries: x=0,627,1254; y=0,418,836,1254.

## Exact selected runtime exports (8.2)

All three images are RGB lossless WebP, 608×388; no image generation, retouch, grade or gameplay change at promotion. Technical recipe: Pillow `ImageOps.fit(board.crop(rect), (608,388), Image.Resampling.LANCZOS, centering=center)`, lossless WebP (method=6, exact=True). Crop rectangles are half-open (left, top, right, bottom); exclude dividing lines. Top-align Executioner to preserve the overhead pommel.

| Runtime name under `assets/pixel/card_unification_v1/upgrade_v3/` | Approved panel / crop / centering | SHA-256 |
| --- | --- | --- |
| knight_iron_oath.webp | A / (1,1,626,417) / (0.5,0.6) | `1b5c9ed4da15271d59dee74363a327f39bf2f6c2dceec9016def9f66561c1880` |
| knight_executioner.webp | A / (1,419,626,835) / (0.5,0.0) | `65d9780810499006bdc16d3efa1b789bd9d8eca9b43febf16b6bd70088863eaa` |
| knight_cleaver.webp | B / (628,837,1253,1253) / (0.5,0.5) | `9f4df52c122a763c7cc084e90571e78bb368816dec0cbada63e72e2a68060c9d` |

V3 override takes priority only for the three Knight IDs; missing/undecodable V3 falls back to exact V2, then legacy. V2 remains unchanged for Ranger/Mage. [Before/after source comparison](../../../docs/qa/anti_slop_art_correction/knight_v3_compare.jpg); [integration evidence](../../../docs/qa/anti_slop_art_correction/KNIGHT_PROMOTION.md).

## Exact generation prompt

Create an original comparison board of SIX separate landscape card illustration candidates for Misdeal, matching the project's canonical knight identity in reference 1 (portrait) and reference 3 (actual combat sprites). Reference 2 shows the OLD three upgrade compositions in top-to-bottom order, but the blue cape/unhelmeted face is incorrect and MUST be replaced. Exact layout: SQUARE image, 2 equal columns by 3 equal rows, six rectangular edge-to-edge panels, each about 1.50:1 landscape. Flat straight exact divisions at 50% width and 33.33% and 66.67% height. No gutters, borders, labels, symbols apart from knight's actual shield heraldry, or text, no frames, no UI. Generate each panel as independent full-bleed illustration. SAME knight in every image: closed spherical dark weathered iron visor with narrow horizontal eye slit and vertical vent slots, brass rivets and worn copper edging, burgundy RED torn cloak and scarf, leather belts, dark red kite shield with simple worn gold cross motif and rim, straight one-handed steel knight sword, no face or skin visible, no blue cloth. Adult human dimensions. SAME fine painterly richly textured realistic dark medieval fantasy style as existing cards, dark smokey neutral timeless surroundings with restrained ember accents, no specific castle or act location. Strong composition, accurate gauntlets/weapon contact and clean differentiation even when reduced to 608x388 and smaller. ROW 1 IRON OATH defense and increased endurance: LEFT A reference-near midshot bracing red shield clearly against a skeleton's blade and obvious controlled steel-on-steel contact; RIGHT B low-angle grounded stance behind the red shield, sword low, incoming skeleton blade intercepted high near the shield rim. ROW 2 EXECUTIONER heavy damage at cost of health: LEFT A old composition near high overhead fierce two-handed downward strike, shield secured at his side/back so no impossible anatomy; RIGHT B distinct diagonal three-quarter pose doing an armored committed high-to-low one-handed decisive attack against one skeletal enemy with shield held defensively behind the swing (no blood or dismemberment). ROW 3 SWEEPING BLOW / CLEAVER splash: LEFT A old composition wide side view, low wide follow-through with one-handed long sword through space toward two distinct skeleton foes, red shield safely in the other hand, restrained warm edge on blade indicating direction; RIGHT B distinctly farther zoomed dynamic three-quarter frontal horizontal sweeping arc with two distinct foes on the right, stance grounded and same red kite shield on left. Avoid any duplicated limbs, weapons, blended panels, overly bright magic, blood spray, excessive particle clutter or clipped head. All six should look like the same established Knight wearing the same gear, emphasis on posture and different attack/defense effect. Render board exactly 2x3 with no decorative frame or typography. Keep all main figures and meaningful weapon contacts away from all panel boundaries for technical extraction.
