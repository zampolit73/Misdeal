# Act I · Armory wall and Laboratory scale review · 2026-12-16

Candidate only. The player requested scale corrections with a matched before/after and then requested the additional wall detail. Await review before changing campaign references. The .gdignore excludes the raw WebP previews from import. The capture script reads them directly. No export, card, formation, actor or gameplay changes.

Base 1fff8515902a617c5bfb26f3808cabffd7116c78. The two project inputs are the selected Armory B (c4b5a0efdb8ffb0f43483297e44c73acd6f68548a33339787d7f2f11888ca3e4) and Laboratory 8 (d8549098130388a1531b39257b509a9464c160f93d62abf5af5ddd6accb3b6f7). No third-party references or additional components. OpenAI ImageGen in the project session, then Godot 4.7.2 Image.resize LANCZOS to 1280×720 and lossless WebP. Internal review only. Upstream terms, historical project rights and release gates remain applicable.

- Armory edit exec-a46420dd-f587-4479-adfa-d92eef8a2bc3. Keep the dark stone workshop, window and forge. Halve the large rack props, lower the bench and shrink its tools. Resized intermediate SHA-256 8a3b0544bc866c52d62be8b9a88ddc22b7ec2de3a1e039ef011f00010227898e.
- Armory wall edit exec-619c7d56-b415-478f-adbe-f36d6363c946. Input is the exact intermediate above. [Wall prompt](wall.md). The firebox grate starts 25 px lower than in production. Translate the existing shader coordinates in the preview instance only.
- Laboratory exec-3f59c96f-5f31-4ff9-8f20-6f9b91c7f341. Preserve the arches, braziers and prominent green tank. Halve the table height, book and bottle sizes. Use small botanical prints above the left end. Identical to the previous player-facing review.

Run scripts/dev/arena_scale_v3_capture.gd via Godot --fixed-fps 60 --script with -- followed by a destination directory. At 1280×720, compare the same paused six actors for planning and 2.3 s into combat. Check the candidate forge at four clock values and compare the first and last frames for the 8 s loop. Headless checks only confirm transforms and texture selection. The full workflow records the framebuffer.
