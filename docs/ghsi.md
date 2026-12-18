# GHSI Compared With This Image

[GHSI](https://github.com/GeeTwentyFive/GHSI) ("Hidden: Source – Enhanced
Edition", GPL-3.0) is a community repack of The Hidden: Source. It has a
client installer and a Windows dedicated server package, `HiddenServer.zip`.
These notes cover the V12 release (2026-11-26). They come from diffing GHSI's
files against the stock `hsb4b-full.zip` this image uses; none of GHSI's
binaries were run.

## Summary

Both projects provide a preconfigured dedicated server. A GHSI server differs
from this image in these ways:

- **Weapon balance:** shotgun damage 17 → 11, FN303 clip 15 → 20, and 4 sonic
  trip alarms instead of 1. This image runs stock b4b values.
- **Server binary:** GHSI's `server.dll` is a different, undocumented build.
  This image uses the stock one.
- **Maps:** GHSI has 105 extra maps and replaces `hdn_decay` and `hdn_origin`
  with `_fixed` versions. This image ships the 15 stock maps.
- **Plugins:** mostly the same set. Both run the H:SM crash and quality-of-life
  plugins and leave pigshove off. GHSI also runs `hsm_bhc`, which has no
  published source, and this image adds Steam group authorization.
- **Settings:** this image has adopted GHSI's weighted Hidden selection,
  voice with alltalk, no taunt cooldown, and 30-minute maps with a 15-second
  join time. It still differs in two ways: GHSI runs 128-tick with forced 128
  rates and zero interp, where this image keeps the default tickrate and
  rates, and this image turns friendly fire on, where GHSI leaves it off.
  128-tick may also change balance, since the Hidden's stamina appears to
  depend on tickrate.

## Client compatibility

Stock and GHSI clients can play together. GHSI's author says so on the
community Discord, and `client.dll` is unchanged. The only known mismatch
comes from the weapon scripts, which both client and server read: a client
whose scripts differ from the server's predicts the wrong FN303 clip size (20
rounds against 15, or the reverse). Damage is decided by the server, so the
shotgun change applies whichever client a player uses. None of this has been
tested.

## What GHSI changes

| File                                   | Change                                                                  |
| -------------------------------------- | ----------------------------------------------------------------------- |
| `scripts/weapon_shotgun.txt`           | `Damage` 17 → 11                                                        |
| `scripts/weapon_fn303.txt`             | `clip_size` 15 → 20                                                     |
| `scripts/weapon_sonic.txt`             | `default_clip` 1 → 4                                                    |
| `scripts/game_sounds_manifest.txt`     | `precache_file` → `preload_file` for weapon sounds                      |
| `bin/server.dll`, `bin/server_i486.so` | Different build (2006-08-18, stock is 2006-06-14); changes undocumented |
| `bin/client.dll`                       | Unchanged                                                               |
| `cfg/server.cfg`                       | Annotated; 128 cmd/update rate, zero interp                             |
| `maps/`                                | 105 extra maps (see [Non-standard maps](#non-standard-maps))            |

GHSI's `server.dll` would run with stock clients, so it could drop into this
image. But nothing says what it changes, so it shouldn't be adopted until its
provenance is known.

## SourceMod plugins

Most of GHSI's plugins are Paegus's "Hidden:SourceMod" (H:SM) plugins, indexed
in an
[archived hidden-source forum thread](<http://web.archive.org/web/20130508142736/http://forum.hidden-source.com/showthread.php?9853-Hidden-SourceMod-(Scripts-Ideas-and-Discussions)>).

| Plugin              | Purpose                                                        | Source                                                                         |
| ------------------- | -------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| `hdn_physcrash`     | Stops a dead Hidden picking up props, which crashes the server | Shipped in GHSI                                                                |
| `hsm_blackdeathfix` | Fixes the black screen after a fatal fall                      | [AlliedMods t=78946](https://forums.alliedmods.net/showthread.php?t=78946)     |
| `hsm_weighter`      | Shows each player's chance of being Hidden next round          | [AlliedMods t=78960](https://forums.alliedmods.net/showthread.php?t=78960)     |
| `hsm_autobot`       | Adds a bot when fewer than two players are on                  | [AlliedMods p=877847](https://forums.alliedmods.net/showthread.php?p=877847)   |
| `hsm_visibility`    | `+visible` lets the Hidden reveal itself                       | [AlliedMods p=1825373](https://forums.alliedmods.net/showthread.php?p=1825373) |
| `hsm_pigshove`      | Beta 5-style shove instead of pigstick (disabled in GHSI)      | [AlliedMods t=78953](https://forums.alliedmods.net/showthread.php?t=78953)     |
| `hsm_bhc`           | "Black Hidden Check" admin command                             | None found                                                                     |

GHSI ships the H:SM plugins only as `.smx` files, but each one is
byte-identical to the build sourcemod.net's compiler produces from its
AlliedMods source, so they are the public releases. `hsm_bhc` is the
exception: it has no surviving source, so it can't be audited or rebuilt.

### Vendored in this repo

All six plugins with source are vendored under [`plugins/`](../plugins), one
folder each, with a README citing the source and a `BUILD.bazel` that compiles
it with `rules_sourcemod`. They compile with SourcePawn 1.12, with only
deprecation warnings. The image installs all of them except `hsm_pigshove`,
which changes gameplay.

A brief code review found nothing malicious: no network, file or database
access, and no obfuscation. Worth knowing:

- `hsm_autobot` temporarily strips the cheat flag from `bot_add` (or briefly
  sets `sv_cheats 1` if `bot_add` doesn't exist), and adds the admin command
  `hsm_bot_add`.
- `hsm_blackdeathfix` and `hsm_pigshove` set health directly and force `kill`.
- Several plugins don't check for invalid or disconnected clients. At worst
  that logs native errors.

### Gamedata

GHSI's `hidden` gamedata (`sdktools.games/game.hidden.txt`,
`sdkhooks.games/game.hidden.txt`) is byte-identical to upstream SourceMod's at
the commit `rules_sourcemod` pins (`3f74606`). AlliedModders has maintained it
since 2009, and this image already ships it as part of SourceMod's stock
`gamedata/`. Only the runtime uses it: `GivePlayerItem`, `TeleportEntity` and
`SetEntityModel` resolve vtable offsets from it. The compiler only needs the
`.inc` files. The offsets match the stock `server.dll`; whether they hold for
GHSI's build hasn't been checked.

## Possible follow-ups

- If LAN players use the GHSI client, apply GHSI's weapon-script and
  sound-manifest edits as text patches on top of `hsb4b-full.zip`. That
  matches GHSI clients without depending on any of GHSI's binaries.
- Consider other H:SM plugins from Paegus's index, such as "Hidden Weight Fix"
  ([p=773165](https://forums.alliedmods.net/showthread.php?p=773165)) and
  "Team-Say Fix" ([t=78959](https://forums.alliedmods.net/showthread.php?t=78959)).

## Non-standard maps

Maps GHSI ships that aren't in stock `hsb4b-full.zip`: 105 in all.
`hdn_decay_fixed` and `hdn_origin_fixed` replace the stock `hdn_decay` and
`hdn_origin`. The server package also leaves out the stock tutorial maps,
`htr_tutorial` and `mtr_tutorial`. Linked maps have a page in GameBanana's
Hidden: Source section; † marks a page that hosts a different version.

In both the client and the server package (98):

`crypt`, `dm_enter_the_dojo_beta4`,
[`hb5_lukefacility_e2l_b4`](https://gamebanana.com/mods/143054),
`hb5_stalkyard2_e2l`, [`hdn_35hp_lava2`](https://gamebanana.com/mods/143056),
`hdn_adrenaline_alpha2`, `hdn_apartment`, `hdn_backyard7`,
`hdn_barrel_warz_v1`, `hdn_boxer`, `hdn_breakthefloor2`, `hdn_carpark_b3`,
[`hdn_castle_b4`](https://gamebanana.com/mods/143059), `hdn_cemetery`,
`hdn_coldblood`, `hdn_coldblood_extended`, `hdn_colosseum_beta1`,
`hdn_deadend`, `hdn_deadend_final`,
[`hdn_deadmeatb4b`](https://gamebanana.com/mods/143061), `hdn_deathtrap`,
`hdn_decay_fixed`, `hdn_decrepit_v3`, `hdn_deliveryboy_b-01`,
[`hdn_demise`](https://gamebanana.com/mods/143063), `hdn_dispatch`,
`hdn_docks_wet_b1`, `hdn_dojo_b1`,
[`hdn_drn0s_downtown`](https://gamebanana.com/mods/143065),
[`hdn_dust`](https://gamebanana.com/mods/143055), `hdn_eminence`,
[`hdn_facilitydocksbeaver`](https://gamebanana.com/mods/143066), `hdn_fear`,
[`hdn_forgotten_b3`](https://gamebanana.com/mods/143067)†, `hdn_forsaken_b4a`,
[`hdn_greenhouse_ghs_v1`](https://gamebanana.com/mods/143068),
`hdn_greenhouse_v3`, `hdn_greenhouse_v4c`, `hdn_highwaters_b2`,
[`hdn_huge_orange_factory`](https://gamebanana.com/mods/143069),
[`hdn_industry_v1`](https://gamebanana.com/mods/143070), `hdn_italy`,
`hdn_jungle_b2`, `hdn_kindergarten`,
[`hdn_laboratory`](https://gamebanana.com/mods/143071),
[`hdn_lockdown_ported`](https://gamebanana.com/mods/143072),
`hdn_luxury_beta2`, `hdn_lv426_b1`,
[`hdn_manufactory_b7`](https://gamebanana.com/mods/143073)†, `hdn_mechanic_b4`,
`hdn_megamaze_v3`, `hdn_mobscene_fix`,
[`hdn_morgue_b6b`](https://gamebanana.com/mods/143075),
[`hdn_moviehouse10_beta1`](https://gamebanana.com/mods/143076)†,
`hdn_narrow_debugged`, `hdn_neon_arena_v2`,
[`hdn_Nova`](https://gamebanana.com/mods/143077),
[`Hdn_Orange_Maze`](https://gamebanana.com/mods/143078), `hdn_origin_fixed`,
[`hdn_overwatch_ghs_v1-3`](https://gamebanana.com/mods/143079),
[`hdn_physics_arena_final`](https://gamebanana.com/mods/143080)†,
[`hdn_physics_arena_v5`](https://gamebanana.com/mods/143080)†, `hdn_PR_labs`,
`hdn_prisonbreak`, [`hdn_psychiatry_b3`](https://gamebanana.com/mods/143081)†,
[`hdn_radioactive_b1`](https://gamebanana.com/mods/143082), `hdn_ravenholm_v2`,
`hdn_reconstructed-wmws`,
[`hdn_resistance_ported`](https://gamebanana.com/mods/143084), `hdn_sac`,
`hdn_sacrelige_beta4`, `hdn_seamadness_fix`, `hdn_silo_omicron`,
`hdn_stalkyard_ext_a2`, `hdn_stalkyard_ext_a3`, `hdn_stalkyard_storm_b1`,
[`hdn_station5_b3`](https://gamebanana.com/mods/143086)†,
[`Hdn_storage`](https://gamebanana.com/mods/143087),
[`hdn_storageaccess_b1`](https://gamebanana.com/mods/143088)†,
`hdn_sub-tech_b1-0`, `hdn_suburb_b8`, `hdn_suburb_b9k`,
[`hdn_supermario`](https://gamebanana.com/mods/143089),
[`hdn_tanqua`](https://gamebanana.com/mods/143090),
[`hdn_toxic_b2`](https://gamebanana.com/mods/143092), `hdn_toxic_test`,
[`hdn_trackinthedark`](https://gamebanana.com/mods/143093), `hdn_trials`,
`hdn_underpass`, `hdn_underpass_b2`,
[`hdn_underpass_b3`](https://gamebanana.com/mods/143096), `Hdn_veikko`,
`hdn_warehouse8e`, `hdn_waterpark_beta3`,
[`hdn_watershed_b3_hotfix`](https://gamebanana.com/mods/143097)†,
[`hdn_watershed_b4a`](https://gamebanana.com/mods/143097)†, `house_of_horrors`,
`ovr_abandoned`

Client only (7):

[`hdn_asylum_ext`](https://gamebanana.com/mods/143057),
[`hdn_dam`](https://gamebanana.com/mods/143060),
[`hdn_deltalab_b2`](https://gamebanana.com/mods/143062), `hdn_disposal_b2`,
`hdn_gotica_v1`, `hdn_manor_b4a`, `hdn_sea_mania_b_01`
