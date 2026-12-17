# Travel 2.39 · Market and road crew

The standard Salt for Flour offer now names Shieldbond. Its card and reader warn if there is no Knight or no other hero to protect. The relic still requires a Knight in formation within 150 of an ally for 12% mitigation. Buying for later remains possible. An owned copy blocks purchase even at zero gold and the card prioritizes that reason. The inventory checks duplicate IDs rather than a slot limit.

Both contractor routes now explain the crew's later bridge repair. The campaign keeps the authored prices. The experimental mill discount and alternate market gear remain confined to review mode.

## Verification

Godot 4.7.2 Linux headless, base 55e5428. Fork the V offer after the boat path with 37 gold, Blind Quiver, a repaired mill, village rations, carter help and no smith iron. Block writing at the temporary slot path, check rollback, retry and submit twice. Resume from Main Menu Continue in another process.

| Action | Gold after | Verified outcome |
| --- | ---: | --- |
| Buy tools | 29 | Crew recruited |
| Leave contractor | 37 | No crew |
| Buy food | 31 | +37 HP as previewed |
| Buy gear | 19 | One Shieldbond beside Blind Quiver |
| Leave market | 37 | Inventory unchanged |

All restored Snare on Trail and False Receipt. Iron was unavailable on this route. A separate fixture earned it at Horseshoe on Door. The route snapshot test verifies free bridge repair after either contribution, and the locked option after passing.

- Market travel passed 550/550 including 24 film cases. Loading the film after autoload initialization fixes the standalone runner's SoundDirector compile failure. Audio cleanup runs before exit.
- Event choices passed 2,069/2,069 across 24 events and 63 choices. Campaign saves passed 391/391.
- Market, road, relic and save GUT suites passed 36/36 tests with 610 assertions. Catalog price expectations now use the JSON numeric type.

Some abrupt process exits reported live resources. Windows visuals and controller input were outside the pass.
