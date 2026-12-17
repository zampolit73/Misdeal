# Travel 2.30 · Crypt Guard trophy preview

## Reproduction

On 9ce6a60, highlight cracked_focus (third), pause, Save & Exit, then Main Continue. The reward scene reconstructed the correct ordered trio but selected dead_mans_shield (first). A subsequent confirmation could take a different item than the one inspected before exit.

Godot 4.7.2 Linux headless, disposable profile, controlled Crypt Guard victory with Knight, Ranger and Mage. Use the real major upgrade choice and reward buttons. The process driver supplied the headless render signal at transitions. No Windows or visual pass.

## Results

1. Select cracked_focus from dead_mans_shield, blind_quiver and cracked_focus. Save & Exit with empty inventory and archive.
2. Continue in a new process. The same trio and third preview return. Save & Exit again. The backup still points at major_upgrade.
3. Continue and confirm twice. The receipt appears once with one relic, the current slot targets Table and the backup is elite_artifact.
4. Continue to Table in a fresh process. One card resolved, one cracked_focus in inventory and one discovery in the archive.

The focused GUT run passed 54/54 cases across seven scripts with 2,493 assertions. Coverage includes read-only selection, manual and cold autosave, missing or unusable hints and a depleted pool with one 50-gold payment despite double confirmation.

The Act II save smoke passed 373/373. Verbose shutdown originally left defeat.wav and its playback live. The smoke script now gives the mixer time to finish using the existing Red Sails shutdown pattern. The repeat log had no leaked instances or resource errors. The 160 ms delay is confined to the test driver.
