# Misdeal — development guide

## Start here

**Current owner priority:** [Reference Gap Closure continuation checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md). This overrides historical next-step notes. Continue from the saved criterion and candidate; do not restart the research or resume Q08 packaging without explicit owner direction. Reconcile with any newer saved checkpoint.

Check the current `main` revision in [zampolit73/Misdeal](https://github.com/zampolit73/Misdeal). GitHub and the checked implementation establish technical status. User approvals establish design and art intent. Read [Concept](docs/CONCEPT.md), [Project State](docs/PROJECT_STATE.md), [Roadmap](docs/ROADMAP.md) and [Decisions](docs/DECISIONS.md). For the next action open [Handoff](docs/HANDOFF.md). Use the [index](docs/INDEX.md) to load only relevant specialist material. Verify connected GitHub tools before asking for access or files.

## Work on Misdeal

- Godot 4.7.x, typed GDScript, small data-driven changes using scenes and Resources. Prioritize the playable vertical slice. Fundamental design, C#/.NET, frameworks and new dependencies require user approval.
- Inspect the current code before fixing a bug. Preserve working progression, combat and approved visuals. Follow the design rules in [Decisions](docs/DECISIONS.md), including D143, D167, D168, D238 and per-screen DS3 migration. Read the [design system](docs/DESIGN_SYSTEM.md) and [asset registry](docs/VISUAL_ASSET_REGISTRY.md) for visual work.
- Use Russian for collaboration and applicable game UI, English for code and file, node, class and resource names. Apply relevant DARK FORGE skills from the project sources when available.
- Submit authorized changes through GitHub in meaningful commits. Update Project State, Handoff and Changelog after significant work, Roadmap when priorities change, and Decisions for new approvals. Keep dated records in the [archive](docs/archive/README.md). Give the user the specific Godot check when one is needed.
- Report static, headless, native and player evidence by revision and scope. Use [F6 QA Hub](docs/QA_HUB.md) for isolated checks and F5 for the live campaign.

## Repository safeguards

- [License Compliance 1.0](docs/LICENSE_POLICY.md) applies to every role. Verify rights, pinned origin and exact file provenance, including original/generated art. Register imports and notices with the change. Run `python scripts/dev/check_licenses.py --inventory` for affected inputs and `--release` before distribution. A failing release gate blocks publication.
- Keep Godot `*.import`, `*.gd.uid` and `*.gdshader.uid` metadata and intentional text-backed art. Ignore the transient `.godot/` cache. Preserve user changes and authored resources. Use the read-only default of the [local Git hygiene tool](docs/LOCAL_GIT_HYGIENE.md) for inspection.
- For pixel VFX, start with the repo [VFX skill](.agents/skills/misdeal-vfx/SKILL.md) and [PixelFX workflow](docs/PIXELFX_WORKFLOW.md). Preserve approved assets and actual combat timing. Preview in F6 before proposing rollout.

`scripts/` contains logic, `scenes/` Godot scenes, `resources/` game data, and `assets/` runtime and source art.
