# Travel 2.14 · Stranded Ranger · 2026-12-15

The two non-rescue choices on Rattling Bridge reuse the first three approved rescue poses. The Ranger braces on the deck when the bag disappears. If the party walks away, he tries to rise, then sinks back. The shot holds through the attempt. The boot line stays at y=500 and the contact shadow stays on the deck. Pose selection is a pure function of local film time. No additional party actor or art files. The rescue, action keys, route, 3.22 s resolution, 6.6 s film and economy are unchanged.

[Paired capture](https://github.com/zampolit73/Misdeal/actions/runs/49633247250) at bfd1d18d9ac01b98a65667ba71e20d44559a4f70 against 989d16629b91030c64a9b62b35eee360d72911bd. [Artifact](https://github.com/zampolit73/Misdeal/actions/runs/49633247250/artifacts/16924637804) SHA-256 c0eb01dc0ec8256677cf9667212c25dcd3533ef942851146717d8df16fdb14ee. Harness and workflow remain on qa/travel-214-stranded. Godot 4.7.2 on Linux, software GL and Dummy audio, isolated profiles, seed 17128. Each capture includes 162 Travel frames at 24 fps including transition overhead.

| Choice | Display | Campaign result | Minimum caption clearance at 1280×720 |
| --- | --- | --- | --- |
| Leave, original and revised | 960×540 | Knight and Mage return without Ranger | 16.18 px |
| Take bag, original and revised | 1280×720 | Same party, 20 gold | 16.18 px |
| Rescue control | 960×540 | Knight and Ranger enter combat for 64 live ticks | 43.76 px |

Road smoke 12,356 checks over 109 contexts, including pose order, replay and foot anchoring. Live routing 2,207 checks over 112 contexts. Zero failures. No exit leaks in the five captures. The software renderer reported unsupported VSync. Separate [F5 rerun](https://github.com/zampolit73/Misdeal/actions/runs/49567237520) for 2.13 passed both jobs after retrying an editor import crash. Windows hardware audio remains untested.
