# The Contractors Fleet (FS25)

> **Development status — 1 January 2027:** installed test package **0.0.3.1** (12 files; SHA-256 `23c7d637aaebfc4ffa1d680924499e0f4ac61796a37800fb97571c062018ceb0`). [Review branch `review/fleet-0.0.3.1`](https://github.com/DonLumioni/FS25_TheContractorsFleet/tree/review/fleet-0.0.3.1), commit `0e80a5757f2f`. This is a development snapshot, not a release or game acceptance. The default-branch sources and release history below remain historical until promoted. 

Spray your trailers and machines in your own fleet colours in Farming Simulator 25 (PC). Take one into the spray booth of a workshop from The Contractors Yard, choose the colours and leave it there for four hours. Publisher: DonLumioni.

**Version 0.0.3.0, an early test version. There is no release to download yet.**

![Spray booth menu](docs/spray_booth_menu.png)

*A drawing of the menu, not an in-game screenshot.*

## What you need
- **A workshop with a spray booth from [The Contractors Yard](https://github.com/DonLumioni/FS25_TheContractorsYard).** The workshops are planned for Yard 0.4.0.0, which isn't released yet. Earlier releases have no spray booth.
- [The Contractors Furniture](https://github.com/DonLumioni/FS25_TheContractorsFurniture), which the Yard needs.
- Optional: [Advanced Damage System](https://github.com/id577/FS25_AdvancedDamageSystem). With it, the booth appears once you have bought that workshop upgrade. Without it, the booth is there from the start.

## How it works
1. Put the machine in the spray booth, unhitch it and get out.
2. Walk up to it on foot and open **Spray booth**.
3. Choose a livery, or change its colours. The machine shows a preview.
4. Choose **Spray it (4 hours)**.

- **Six liveries** that you can rename, each with a colour for the bodywork, the second colour and the wheels. Any of the three can be left as it is.
- **32 colours** in the palette. You can type other colours into `modSettings/FS25_TheContractorsFleet/liveries.xml` as hex codes.
- **Four in-game hours per job.** The machine can't be hitched, driven, reset or sold until it's done, and the booth takes one machine at a time. The booth shows the time left, and you get a message when it's ready.
- **Its own colours** puts the original paint back, also in four hours.
- Made for the game's own machines and for those of other mods.

## Good to know
- Spraying is free for now, and there is no logo on the machine yet.
- The mod works out which parts are paint. If a machine comes out wrong, open an issue with your `log.txt`: every job writes there what it painted.
- Another vehicle can still push a machine that is being sprayed.
- Fresh paint doesn't remove wear.
- Multiplayer hasn't been tested in the game yet.

## Source
`source/` is the mod itself. `tools/` has the scripts that write the menu, draw the icons and check the mod's scripts outside the game.

## Assets
The icons are made by our own scripts. No third-party mod assets or code are included.

## Version history
Test versions only so far.
- 0.0.3.0: a job takes four in-game hours, with a clear notice in the menu.
- 0.0.2.0: new look for the menu.
- 0.0.1.0: first version: liveries, palette and preview.
