# Misdeal — development guide

## Start here

**DARK FORGE 5.5.** Follow the current user request and its conversation topic first. Check the latest [main](https://github.com/zampolit73/Misdeal), [Handoff](docs/HANDOFF.md) and [Project State](docs/PROJECT_STATE.md). Use [the queue](docs/forge/board.json) and [dispatcher guide](docs/forge/README.md) for shared work. For resumption prefer `python3 tools/dark_forge/forge.py next --id ID` or `--owner SESSION`, then `--stream STREAM` if only the topic is known. Never adopt another owner or switch topics on a miss. Only when no topic is available use the queue focus. Never infer a new assignment from a historical entry. Do not resume Q08 or publish a build without explicit owner direction.

For offline art preparation use the [studio commands](docs/forge/README.md) when relevant. Consult docs/forge/ART_BIBLE.md for hands and table. For studio iterations use shelf, reference and insights where helpful. Parallel drafts never replace complete captures. Choose only the needed path via forge.py art, keep prior checkpoints and paired previews, and verify live changes in Godot. Keep BoneDry experimental and isolated. Never use cache hits as live acceptance or promote studio output automatically.

Use the checked implementation for technical state and owner decisions for design and art. Review the relevant [Concept](docs/CONCEPT.md), [Roadmap](docs/ROADMAP.md), [Decisions](docs/DECISIONS.md) and [index](docs/INDEX.md). Verify connected GitHub tools before asking for files. [Reference Gap Closure](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md) supplies historical typography evidence only. Do not restart research from it.

Choose the smallest safe scope from the actual diff and impact. FAST handles one reversible local edit or concept directly with one lead and focused self-check. STANDARD checks the affected scenario, return path and adjacent regressions. FULL covers rules, balance, progression, saves, shared architecture and releases. Unknown impact starts at STANDARD. Escalate on risk. Keep all project gates including live visual evidence, origin checks and explicit approvals. No automatic producer round, agent fan-out or new reports for small work. Only delegate independently scoped work when authorized and useful. Reuse unchanged context by blob SHA in a session. Reuse test results only for matching inputs, revision, environment and scope. Use a short result, proof and remaining risk.

For parallel or multi-session edits, publish the reservation against current main before writing, one session per path. If a claim fails, reload and choose only within scope. No forced updates. Preserve the evidence and revision of each check. Use a lightweight direct path for single-session edits, respecting existing reservations. Keep all coordination metadata out of runtime.

For an implementation request, finish the requested outcome in the current session. Identify the acceptance checks, inspect the affected files, implement, verify, fix real failures and follow the matching GitHub runs through completion. No routine "continue" prompt between steps. Stop at an actual blocker or an owner-only decision. Keep a reproducible checkpoint if blocked. No unattended work is implied after the session ends.

For unfamiliar code use `python3 tools/dark_forge/forge.py context --paths PATH` to find references, consumers, likely tests and historical evidence. Inspect dynamic loading, autoloads and uncommitted edits separately. For a claimed task use `next --id ID --owner SESSION` and inspect cycle and pending gates. Group same-revision evidence with `submit --checks FILE`. Publish acceptance separately after the review checks succeed. A failed job may be retried separately for transient infrastructure failures on unchanged inputs. Fix reproducible failures and test the new revision.

For related tasks use one `python3 tools/dark_forge/forge.py batch --paths FILE1 FILE2` or read [memory](tools/dark_forge/memory.json) and affected tasks online. Check approved references, earlier failures, dependencies and active reservations. One lead per batch. Verify a pilot before extending it, then each item and the complete change. Use --items for multi-session series following the [guide](docs/forge/README.md). Prepare only independent inputs while checks run. Resolve forge-visual.json warnings by inspecting actual frames before claiming visual acceptance. Preserve failed checks on rework and add only confirmed lessons. Never silently promote a technical baseline to an art decision.

## Local visual iterations

For a series of isolated table art edits, run `python3 tools/dark_forge/forge.py plan --paths ...` with the actual files and risks. When the plan includes `preview`, use [paired Table checkpoints](docs/forge/README.md#table-visual-checkpoints) on `visual/table/<task>-<session>` before integrating the series. Keep the reservation and a pointer to the branch on main. Each preview push is a recoverable checkpoint with paired before/after renders. Inspect both sizes and motion. Fix the candidate there. If ineligible, mixed, stale or unavailable, use the existing full path. A single final edit may go straight to full validation.

Integrate the finished visual diff and current board checkpoint together in one fresh main commit. Never use a preview as acceptance, skip CI on runtime changes, or replace final evidence with an earlier SHA. Follow all final main runs including campaign, F5 and GUT through completion. Preserve comparisons and publish review and acceptance separately.

## Work on Misdeal

- Godot 4.7.x, typed GDScript, small data-driven changes using scenes and Resources. Prioritize the playable vertical slice. Fundamental design, C#/.NET, frameworks and new dependencies require user approval.
- Inspect the current code before fixing a bug. Preserve working progression, combat and approved visuals. Follow the design rules in [Decisions](docs/DECISIONS.md), including D143, D167, D168, D238 and per-screen DS3 migration. Read the [design system](docs/DESIGN_SYSTEM.md) and [asset registry](docs/VISUAL_ASSET_REGISTRY.md) for visual work.
- Use Russian for collaboration and applicable game UI, English for code and file, node, class and resource names. Use current installed DARK FORGE roles with these 4.0 rules. Historical 1.3 ZIPs are fallback references only.
- Submit authorized changes through GitHub in meaningful commits. Replace the relevant summary in Project State after significant work, put next actions in the queue, record dated history in Changelog, change Roadmap for priorities and Decisions for approvals. Keep Handoff short and stable. Keep dated records in the [archive](docs/archive/README.md). Give the user the specific Godot check when one is needed.
- Report static, headless, native and player evidence by revision and scope. Use [F6 QA Hub](docs/QA_HUB.md) for isolated checks and F5 for the live campaign.

## Repository safeguards

- [License Compliance 1.0](docs/LICENSE_POLICY.md) applies to every role. Verify rights, pinned origin and exact file provenance, including original/generated art. Register imports and notices with the change. Run `python scripts/dev/check_licenses.py --inventory` for affected inputs and `--release` before distribution. A failing release gate blocks publication.
- Keep Godot `*.import`, `*.gd.uid` and `*.gdshader.uid` metadata and intentional text-backed art. Ignore the transient `.godot/` cache. Preserve user changes and authored resources. Use the read-only default of the [local Git hygiene tool](docs/LOCAL_GIT_HYGIENE.md) for inspection.
- For pixel VFX, start with the repo [VFX skill](.agents/skills/misdeal-vfx/SKILL.md) and [PixelFX workflow](docs/PIXELFX_WORKFLOW.md). Preserve approved assets and actual combat timing. Preview in F6 before proposing rollout.

`scripts/` contains logic, `scenes/` Godot scenes, `resources/` game data, and `assets/` runtime and source art.
