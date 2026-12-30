# Football Kick Simulator

Roblox football simulator built with Luau and Rojo.

## Creative direction

- Premium sports presentation: deep navy, electric blue, clean white, and lime accents.
- Core loop: train power, charge and time a kick, earn coins based on distance, improve your record, and unlock new venues and player cosmetics.
- Multiplayer-safe design: each player has an individual training ball and server-validated kick requests.
- Stadiums are intended to use carefully selected 3D assets or custom meshes, not a giant pile of primitive Parts.

## Current systems

- Training input: **E**.
- Charged kick: **hold F, release to shoot**.
- Jump: **Space** (default Roblox character control).
- Responsive HUD with strength, coins, best distance, kick charge meter, and action buttons.
- Player attributes for Strength, Coins, TotalKicks, and BestDistance.
- DataStore loading, autosaving, and shutdown saving (requires Studio API access to be enabled in a separate test experience).
- Per-player ball spawning and server-side kick validation.

## Project structure

```
default.project.json
src/
  ReplicatedStorage/Shared/Config/GameConfig.lua
  ServerScriptService/Server/
    Bootstrap.server.lua
    Services/
      PlayerDataService.lua
      KickService.lua
  StarterPlayer/StarterPlayerScripts/Client/
    GameController.client.lua
```

## Local development

1. Clone this repository.
2. Open PowerShell in the repository folder.
3. Run `rojo serve`.
4. Open the project in Roblox Studio and connect the Rojo plugin to `localhost:34872`.
5. Pull the latest changes in GitHub Desktop before testing code updates.

## Important production notes

- Do not treat the current Baseplate as the final map. The stadium art pass is a separate milestone and will use reviewed mesh/model assets or custom Blender assets.
- Review Creator Store assets before inserting them. Check creator, rating, triangle/mesh counts, permissions, and especially any included scripts. Disable or remove scripts that are not explicitly needed and understood.
- Club names, official crests, sponsors, kits, and player likenesses may require permission or licensing for commercial publication.
- DataStore access is disabled in Studio by default. Enable **Game Settings → Security → Enable Studio Access to API Services** only in a separate test experience, not against production player data.
- Test with multiple clients, network simulation, and a published test experience before release.
- Do not add API keys, tokens, or credentials to this repository.
