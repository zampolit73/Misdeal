# Firepot V3.1 walk trial — rejected for production

Base V3 from firepot_v3_candidate.zip, WebP SHA256 8eb425b034fa6a0b583ff367925886b9a051c2e2cea32a11c8ceadaa4f6b9073. Generated with OpenAI ImageGen, reference V3, generation 24a42f28-a755-4a7e-98c4-865e4bb242a1, source SHA256 0a9a19a68823966c230dbeabaf3684e5dd6d989a48143778fa6eb59ac9668e1c. Run python pack.py source.png with Pillow. QA only. No runtime substitution or rights clearance.

![Six poses at 120 ms per cel](cycle.gif)

All six poses differ and end at exclusive y93. At 1x the torso loses V3 texture, the hands and pot shrink. Poses 2/5 and 3/6 repeat nearly the same contour. Reject as a full-body replacement. Next use V3 upper body unchanged and author the opposite support leg with a dark far boot crossing behind a lighter foreground leg. Check consistency at idle transition, then throw recovery. Native playback and license inventory pending.

## V3.2 gait candidate

![V3 left vs V3.2 right](compare.gif)

OpenAI ImageGen lower-body parts 9f845477-a24e-492a-9d59-a7da11374f31 using V3 as reference. Run python pack32.py then copy check32.gd.txt to check32.gd and run godot --headless --script check32.gd from this directory. Godot 4.7.2 PASS on 30 cells including identical top 64 pixels of all walk frames and unchanged remaining rows. GIF approximates 7 fps. Review the lifted knee, especially the wrap to pose 1 and the short second step on moving ground. Next check native firepot_trio, throw recovery and provenance before promotion. No runtime edits.
