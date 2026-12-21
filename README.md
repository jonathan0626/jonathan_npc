<picture>
  <source media="(max-width: 640px)" srcset="./docs/images/cover-mobile.webp">
  <img src="./docs/images/cover.webp" width="100%" alt="Custom NPCs · FiveM">
</picture>

Place local NPCs in a FiveM world and give them a greeting, a looping animation or a floating label when players approach.

<p align="center">
  <a href="#install">Install</a> &nbsp;·&nbsp;
  <a href="#configure">Configure</a> &nbsp;·&nbsp;
  <a href="#verify">Verify</a>
</p>

<img src="./docs/images/gameplay.png" width="100%" alt="An in-game merchant with a custom appearance beside a Traditional Chinese conversation panel">

<p align="center"><sub>In game · Merchant NPC on a live FiveM server. The dialogue panel is a separate resource.</sub></p>

## Install

From the server data directory, clone the resource alongside your other FiveM scripts.

```sh
git clone https://github.com/jonathan0626/jonathan_npc.git resources/jonathan_npc
```

Add this line to `server.cfg` and restart the server.

```cfg
ensure jonathan_npc
```

The pedestrian and husky use stock models at Galileo Observatory. Static placements run without ESX or a database.

## Configure

Add an entry to `Config.NPCs` in [config.lua](config.lua). The fourth coordinate sets the heading in degrees. The ped spawns one unit below the supplied Z coordinate.

```lua
table.insert(Config.NPCs, {
    model = 'a_m_m_business_01',
    coords = vector4(-1040.178, -2734.136, 20.169, 162.255),
    animation = { dict = 'gestures@m@standing@casual', name = 'gesture_hello' },
    text = 'Welcome to the city'
})
```

Models accept names, integer hashes and decimal hash strings. Static placements and saved appearances share one pending model request even when one uses a name and the other uses a signed or unsigned hash. Start custom model resources first.

For a scenario, use `animation = 'WORLD_HUMAN_STAND_IMPATIENT'`. Omit `animation` and `text` for a silent bystander.

| Setting | Default | Effect |
| --- | ---: | --- |
| `SpawnDistance` | 70 m | Create the local ped when a player approaches. |
| `DespawnDistance` | 90 m | Remove it beyond the outer radius to avoid repeated spawns at the boundary. |
| `AnimDistance` | 10 m | Start or stop the animation. The greeting repeats every 11 seconds. |
| `TextDistance` | 8 m | Draw nonempty labels in range. |
| `LoadTimeoutMs` | 8000 ms | Stop waiting for a model or animation dictionary and retry later. |

Two client workers handle all placements. One checks proximity every 200 ms nearby or 750 ms when distant. The other draws active labels each frame and sleeps when none are in range.

### Saved appearances

The optional airport greeter uses the same spot as the example above. Choose one placement. Start [oxmysql](https://github.com/overextended/oxmysql) before this resource and put the identifier in a **private, uncommitted server configuration**.

```cfg
set jonathan_npc_greeter "REPLACE_WITH_APPROVED_IDENTIFIER"
ensure oxmysql
ensure jonathan_npc
```

Use plain `set`. Keep the value out of `setr`, `sets` and shared Lua files. For older installations, remove real identifiers from `Config.NPCIdentifiers` in `config.lua`. Move placements into [server/identifiers.lua](server/identifiers.lua) and read each key from a separate server variable. Existing shared entries still load, but clients receive shared files.

The server resolves configured slots against `users.identifier`. The `users.skin` JSON must have a `model` and can include `components`, `headBlend`, `faceFeatures`, `headOverlays`, `hair` and `eyeColor`. Concurrent lookups share a query and successful results are cached for five minutes. Only use appearances approved for display to all players.

## Verify

Run the mocked client and server checks from the resource directory with Lua 5.4.

```sh
lua tests/run.lua
```

In FiveM, restart `jonathan_npc` and visit the observatory at `(-461.39, 1112.47, 331.42)`. Within 10 m the pedestrian starts a coffee animation and the husky sits nearby. Within 8 m the label appears. Walk beyond 90 m, return and check that each ped appears once. Stop the resource to check cleanup.

<p align="center">
  <a href="https://github.com/jonathan0626#fivem-scripts"><picture><source media="(max-width: 720px)" srcset="./docs/images/j-tech/all-mobile.svg"><img width="100%" src="./docs/images/j-tech/all.svg" alt="J-Tech Scripts — All 12 FiveM scripts"></picture></a><br>
  <a href="https://github.com/jonathan0626/jonathan_object"><picture><source media="(max-width: 720px)" srcset="./docs/images/j-tech/object-mobile.svg"><img width="33.33%" src="./docs/images/j-tech/object.svg" alt="World Objects — Props and prompts"></picture></a><a href="https://github.com/jonathan0626/jonathan_propmenu"><picture><source media="(max-width: 720px)" srcset="./docs/images/j-tech/propmenu-mobile.svg"><img width="33.33%" src="./docs/images/j-tech/propmenu.svg" alt="Prop Menu — Inspect 3D models"></picture></a><a href="https://github.com/jonathan0626/jonathan_animal"><picture><source media="(max-width: 720px)" srcset="./docs/images/j-tech/animal-mobile.svg"><img width="33.33%" src="./docs/images/j-tech/animal.svg" alt="Wildlife — Capture animals"></picture></a>
</p>

[MIT license](LICENSE)
