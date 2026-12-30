# Football Kick Simulator

Roblox football simulator built with Luau + Rojo.

## Controls
- **E**: train strength.
- **Hold F, release**: charge and shoot.
- **Space**: jump.

## Current development build
- Premium dark sports HUD with strength, coins, distance record and kick charge meter.
- Server-side training cooldown with clear feedback.
- Individual player ball, respawn recovery and validated kick requests.
- First playable venue: Kick Arena, with pitch lines, goals, grandstands, roof canopies, floodlights, scoreboard and stadium lighting.
- DataStore progression with autosave; persistent saving must be tested in a published private test experience with API access enabled.

## Local workflow
1. Clone this repository.
2. Run `rojo serve` from the project folder.
3. Connect the Roblox Studio Rojo plugin to `localhost:34872`.
4. Pull updates in GitHub Desktop; Rojo syncs the files into Studio.

## Important
This is an active prototype, not a finished commercial release. The Kick Arena is a first in-game environment pass; additional original stadiums, custom mesh assets, player animations, sound design, mobile layout and multiplayer balancing still need dedicated development and Studio testing. Do not use unreviewed Creator Store models or copyrighted club branding without permission.
