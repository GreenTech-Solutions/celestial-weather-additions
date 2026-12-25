> Players: the description, downloads and discussion are on the [mod portal page](https://mods.factorio.com/mod/celestial-weather-additions-updated).

# Celestial Weather Next

Source of the `celestial-weather-additions-updated` mod: visual weather for vanilla and modded planets in Factorio 2.1 and Space Age.

## Upstream

A fork of [shibadisaster/celestial-weather-additions](https://github.com/shibadisaster/celestial-weather-additions) (remote `origin` in a local clone). The base is upstream tag `v1.2.1` (`86469ba`). The first fork commit on top of it is `d9d40bb`. The fork ports the mod to Factorio 2.1, merges in Celestial Weather by Varaxia as forked for 2.1 by TheN8mare (`celestial-weather/`, copied in and since then fixed: its planet settings show only with their planet mod, its rain no longer replaces ambient sounds, the Muluna particle amount works), adds Nauvis, Cerys and Maraxsis weather and Real Wind support, and lets saves with any of the three predecessors switch over (`migrates_from` in `info.json`).

Upstream went on separately: its 2.0 line reimplements the Celestial Weather effects under new setting names and declares this mod incompatible. Nothing from it is merged here.

Setting names match Celestial Weather and Celestial Weather Additions 1.2. Do not rename them: player settings depend on them.

## Layout

| Path | What |
| --- | --- |
| `settings.lua` | Startup settings. Requires `celestial-weather/settings.lua` first. Planet settings exist only while their planet mod is installed. With Real Rain or Real Wind, the overlapping Nauvis settings are hidden and forced off |
| `data-updates.lua` | Runs the Celestial Weather effects, then one file per planet from `weather/`, then `compat/real-wind.lua`, then the two smoke passes from `common/` |
| `celestial-weather/` | Celestial Weather (Varaxia, 2.1 fork by TheN8mare): settings and effects for Vulcanus, Fulgora, Aquilo, Moshine, Corrundum, Muluna, Lignumis, Frozeta, Lemures, Nix and the Paracelsin snow |
| `weather/` | Effects of each planet from Celestial Weather Additions and of Nauvis, Cerys and Maraxsis |
| `common/` | Shared particle and fog templates. `presets.lua` holds the default and preset values of every planet with a weather preset. A new amount, speed, size or color setting of such a planet goes there too, and `tests/lua/test_presets.lua` compares the defaults with `settings.lua`. The engine allows 255 `trivial-smoke` prototypes in the whole game: `smoke-dedup.lua` merges identical smokes of this mod, `smoke-entities.lua` turns sparse effects of one fixed size into `smoke-with-trigger` entities (the size goes into the animation), and other effects only when the game would not load otherwise |
| `compat/real-wind.lua` | Adds the planets with weather to Real Wind's `real-wind-planets` registry with speed multipliers. An entry from another mod for the same surface wins |
| `control.lua` | Freezes Paracelsin at night while both its changes and constant darkness are on, and lets time run again when either is turned off. It drops the Lua storage handed over by a predecessor without reading it (none of them used it) |
| `migrated_storage.lua` | Copy of `lua/migrated_storage.lua` from factorio-mod-tools. The check fails if it differs |
| `graphics/`, `sounds/` | Textures and the rain sound |
| `locale/` | English, Russian and Chinese text |
| `tools/portal/` | Mod portal page: text (`description.md`) and other fields (`details.json`) |

## Checks and releases

Checks, the load test and releases run through [factorio-mod-tools](https://github.com/GreenTech-Solutions/factorio-mod-tools) (`.github/workflows/release.yml`). Run `factorio-mod-check` locally before a pull request. A pull request with a release-triggering commit needs a `changes/<name>.<type>` fragment or the `no-notes` label (details in the factorio-mod-tools README). The release workflow writes the version and `changelog.txt`, so do not edit them by hand.

The mod portal page is set from `info.json` and `tools/portal/` on a push to `master` that changes them and after a release (`portal.yml`).

## License

[MIT](./LICENSE), as every mod it is made of.

## Credits

- Varaxia, the author of Celestial Weather
- shibadisaster, the author of Celestial Weather Additions
- TheN8mare for the 2.1 fork of Celestial Weather
- lyx_kljk for the Chinese translation of Celestial Weather
