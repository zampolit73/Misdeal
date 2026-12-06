# Demo readiness 14.2 — live Travel V5 regression gate

2026-12-06. Source main `112e90d1f3d2b35efa55fec50a1c7e5781764b56`, Godot 4.7.2. [Actual local evidence and complete small logs](travel_v5_gate142.json). No production code, gameplay, media or approval changes.

## Triage on unchanged production code

- Merchant source run reproduced 7/1596 failed assertions. The Blood Ledger blood action intentionally shows “Книга раскрыта. В строке ещё нет подписи.” before the handoff (3.22s), then “Книга приняла плату.” plus the exact committed finding. The [user-approved clean-table decision](../../archive/2026-12-03-documentation-optimization/docs/DECISIONS.md#blood-ledger-visual-pilot--чистый-стол--3-декабря-2026) preserves Travel as the actual story moment, not an obsolete receipt or glow. `act_choice.gd` supplies the actual finding; `travel_transition.gd` implements the timed caption. The old assertion incorrectly required static catalog narration. Now checks exact pre/paused/at/post caption + stable wizard line in **all 69** contexts; absent finding, presentation-only gold/catalog-title fixtures; no obsolete glow. Existing sound/prop/nav assertions retained.
- Forge source run reproduced 1/229 failed assertions. The [historical approved rollout](../../archive/2026-12-03-documentation-optimization/docs/PROJECT_STATE.md) made Debtor Bones a live Relic V5 scene. Production uses the real 6.6s renderer; direct QA intentionally stays V4. Require correct renderer/clock/context/action/role, one finish and Table navigation despite repeat calls, overlay cleanup, and explicitly prove four-second V4 for both Forge and Debtor Bones. No runtime change.
- Real `blood_ledger_receipt_smoke.gd` tests event buttons, grant/save idempotence, actual reward title, skip/no-Travel, Table highlight and clean restored save. Initial accelerated fixed-fps invocation timed out; unmodified driver passes at real time (no `--fixed-fps`). No claim of a production crash from that invalid accelerated harness.

## Results — actual mounted E

The existing 877,523,685-byte E pack from 14.1 (`56c2f53`, exact unchanged runtime/asset input relative to current main) was mounted in empty cwd/isolated profiles. The two revised QA scripts were external; road/relic/ritual and real receipt were embedded. Source runs also verified both revised fixtures.

| Family | Contexts | Successful assertions |
| --- | ---: | ---: |
| Merchant | 69 | 1879/1879 |
| Forge | 19 | 236/236 |
| Road | 112 | 2207/2207 |
| Relic | 39 | 1017/1017 |
| Ritual | 54 | 1407/1407 |
| Total | 293 | 6746/6746 |

Real Blood Ledger 4/4 routes. All six exit zero; strict gate verifies exact complete markers, all actual route IDs, rejects fallback-only, partial/duplicate results and runtime errors. Post-terminal exact Godot teardown diagnostics remain OPEN (Forge, Ritual, receipt in these mounted runs; variable historical Relic/campaign counts). No suppression of runtime failures. All 13 Python helper tests pass. The internal export workflow now runs these five embedded fixtures and actual receipt in fresh profiles. No player package.

14.1 [export 47640926438](https://github.com/zampolit73/Misdeal/actions/runs/47640926438) SUCCESS; original artifact 15984670147 SHA256 `f2dde3c5f4c45cf85fe2756573a3ba8b3da5521200f0afb3708945d2d71afd63` matches published digest, CRC and all 35 member hashes verified. D 926,622,753 → E 877,523,562 bytes (−49,099,191), 5802 retained SHA matches, 1875 UID/27 class records; independent runtime replay of both raw/F6 gates, Final Five, Travel II and both acts PASS; shutdown findings OPEN. [Smart QA 47640926424](https://github.com/zampolit73/Misdeal/actions/runs/47640926424) still in progress at last check; import/control planning passed. Do not mark it complete or assume the later commit preserved it (concurrency may cancel old runs). Verify actual 14.2 CI and artifact digest next. Prior 14.0 success remains verified. Investigate actual terminal leak ownership with verbose traces, compare source/pack and avoid modifying approved presentation to silence warnings. Native/human/Windows and strict rights gates remain open.
