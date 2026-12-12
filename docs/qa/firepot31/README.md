# Firepot V3.1 walk trial — rejected for production

Base V3 from firepot_v3_candidate.zip, WebP SHA256 8eb425b034fa6a0b583ff367925886b9a051c2e2cea32a11c8ceadaa4f6b9073. Generated with OpenAI ImageGen, reference V3, generation 24a42f28-a755-4a7e-98c4-865e4bb242a1, source SHA256 0a9a19a68823966c230dbeabaf3684e5dd6d989a48143778fa6eb59ac9668e1c. Run python pack.py source.png with Pillow. QA only. No runtime substitution or rights clearance.

![Six poses at 120 ms per cel](cycle.gif)

All six poses differ and end at exclusive y93. At 1x the torso loses V3 texture, the hands and pot shrink. Poses 2/5 and 3/6 repeat nearly the same contour. Reject as a full-body replacement. Next use V3 upper body unchanged and author the opposite support leg with a dark far boot crossing behind a lighter foreground leg. Check consistency at idle transition, then throw recovery. Native playback and license inventory pending.

## V3.2 gait candidate

![V3 left vs V3.2 right](compare.gif)

OpenAI ImageGen lower-body parts 9f845477-a24e-492a-9d59-a7da11374f31 using V3 as reference. Run python pack32.py then copy check32.gd.txt to check32.gd and run godot --headless --script check32.gd from this directory. Godot 4.7.2 PASS on 30 cells including identical top 64 pixels of all walk frames and unchanged remaining rows. GIF approximates 7 fps. Review the lifted knee, especially the wrap to pose 1 and the short second step on moving ground. Next check native firepot_trio, throw recovery and provenance before promotion. No runtime edits.

## V3.3 native review · 13 December 2026

[3.2 run](https://github.com/zampolit73/Misdeal/actions/runs/49026637861) and [3.3 run](https://github.com/zampolit73/Misdeal/actions/runs/49026892651) both passed firepot_trio in Godot 4.7.2, 1280×720, 60 Hz. All 10 evidence checksums verified. Identical gameplay e481c4824adc29dc1b91322cc33f2e9f8d3875c93d189690552a5fd07ba4a69b and mixer WAV 28288cff5d283ed78a35d39452d68dd1cfd187ad88d246452cc07b51f364ca3e between candidates. Separate local headless diagnostic vs live matched 5264 entries after ID normalization excluding 20 mixer cues. Local dummy shader errors, exit leaks and mixer voice differences preclude headless audiovisual acceptance.

![Before](native32.png)
![After](native33.png)

[Muted 1x speed crop](throw.mp4). Six steps and wrap, then throw. Attack cel 5 at engine frames 429–433 now shows a low pot before idle at 434. Only cell 17 changed from V3.2. Smaller jar and simplified detail remain visible. OpenAI ImageGen e43549c4-c79f-42ca-96bd-2dc9e1630015 from V3.2 attack strip, recovery.png packed via pack33.py. V33 WebP SHA256 c6dba09c659bd006e2517935247d6866c795e1dab0fcafdc0be58a52707dcd4a. QA only. Before promotion verify owner preference, rights, production comparison at 960×540 and 1280×720. Exclude workflow. Main unchanged.
