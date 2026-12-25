# UI ASSET CONTRACT — `{{task_id}}`

## Purpose and ownership
- Project/feature/screen/version: `{{...}}`
- Player-facing function: `{{...}}`
- UI designer owner: `{{...}}` / artist owner: `{{...}}` / developer owner: `{{...}}`
- Art Bible / GDD / engine version references: `{{...}}`

## Component specification

| Item | Requirement |
|---|---|
| component_id | `ui_<screen>_<component>` |
| component type | icon / button / panel / frame / card / atlas / animation |
| states | default, hover, focus, pressed, disabled, selected, error (if applicable) |
| visual reference | approved mockup and version |
| desired source | editable art source file format, if available |
| export | actual file format and dimensions; don't invent them |
| pixel grid / scale | pixel scale and filtering strategy, if pixel art |
| alpha / color | transparency, color space and texture requirements |
| nine-slice | stretch borders and safe content bounds (if used) |
| animation | frames, FPS, loop, interruptibility (if used) |
| naming | project convention and variant suffixes |
| import | target engine, import/filter/compression constraints |
| performance | texture size / atlas / memory budget if provided |

## State preview / acceptance

- [ ] All required states visually distinguishable.
- [ ] Focus state distinct from selected state.
- [ ] Disabled state communicates reason if gameplay-relevant.
- [ ] Text is not permanently embedded in decorative frames when localization is needed.
- [ ] Correct alpha and scaling; no edge seams at target size.
- [ ] Technical source and exported assets clearly separated.
- [ ] Actual asset and its metadata exist; no placeholder named as complete.
- [ ] Verified import into engine? `yes / no / not requested` plus evidence.

## Handoff
- Delivered: `{{existing_paths}}`
- Not delivered: `{{missing}}`
- Open questions: `{{...}}`
- Status: `concept / source_created / export_created / imported / verified`
