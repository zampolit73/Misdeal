# QA report import · 2026-12-16

[Main smoke on 1be0878](https://github.com/zampolit73/Misdeal/actions/runs/49838373544) reported a reimport error on wager_contact_extra.csv and aborted with double free or corruption. Godot treats CSV files as translation tables by default. These columns are measurements such as HP and frame counts. They are not locales.

## Reproduction

For each trial copy the 24 CSV files directly under docs/qa into the same directory of a fresh minimal project with only a project.godot file. Use the Linux binary and checksum from scripts/ci/install_godot_linux.sh. Run Godot with --headless --path PROJECT --editor --import --quit. For the second group include the matching .csv.import files from this revision. Count generated .translation files after each run.

| Fresh project, Godot 4.7.2 | Exit codes | Translation files |
| --- | --- | --- |
| Original reports only | 134, 139, 139 | 297, 76, 75 |
| Same bytes with importer set to keep | 0, 0, 0 | 0, 0, 0 |

The different failure points are consistent with a nondeterministic crash. This reproduces a trigger without any game scripts or add-ons. It does not establish the cause of every historical Godot failure.

All 24 reports retain their paths and content. Four other tracked reports already sit under .gdignore. The CI test checks tracked reports recursively before import. For new reports use a sibling .csv.import with Keep File or an isolated report directory with .gdignore. Do not hide the whole docs tree since some QA resources are loaded by Godot.

[Full main smoke after the import change](https://github.com/zampolit73/Misdeal/actions/runs/49849862094) passed on cdb7184. The [separate clean QA import](https://github.com/zampolit73/Misdeal/actions/runs/49850983086) also checked that no translation files were generated under docs/qa.
