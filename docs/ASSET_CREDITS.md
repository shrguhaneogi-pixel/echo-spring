# Asset credits

- **Starter source and scene visuals.** Creata Academy / Creata Games, Godot Platformer Starter, revision 512b06bbf182f441c33e6e42064f680725a8b482. It includes code, tests, scenes, ColorRect visuals and instructional text. Preserve the 2026 Creata Academy notice and the full [upstream MIT license](../LICENSE). [Upstream repository](https://github.com/creata-games/godot-platformer-starter)
- **Engine-supplied resources.** Labels use Godot's built-in theme and font. The export emits Godot-supplied PNGs and runtime files. The tracked starter contains no standalone images, font files, audio, shaders, add-ons or native extensions. Before distribution, include the upstream license and make the Godot engine license and relevant bundled third-party notices available with the Web build. [Godot license guidance](https://docs.godotengine.org/en/stable/about/complying_with_licenses.html)
- **Future assets.** Record author, asset path, source URL, exact license, modifications and any required credit before incorporating an asset. Harvest permits licensed assets and prohibits AI-generated assets. [Official Harvest rules](https://itch.io/jam/harvest)

## Mission 04 presentation

- **Kenney Pixel Platformer 1.2.** The original archive entries `Tiles/Characters/tile_0002.png` and `Tiles/Characters/tile_0003.png` provide the two player poses. They are kept in `assets/kenney/pixel-platformer/` alongside the pack's CC0 1.0 notice. [Official Kenney source](https://kenney.nl/assets/pixel-platformer)
- **Kenney Pixel Platformer Industrial Expansion 1.0.** The original `Tiles/` entries `tile_0005.png`, `tile_0011.png`, `tile_0028.png`, `tile_0042.png`, `tile_0078.png`, `tile_0085.png`, `tile_0088.png`, `tile_0108.png` and `tile_0109.png` provide girders, panels, exit door, warning icon, echo piston, steel cap, stripe and pipes. They are kept in `assets/kenney/industrial/` alongside the pack's CC0 1.0 notice. [Official Kenney source](https://kenney.nl/assets/pixel-platformer-industrial-expansion)

The selected PNG bytes were copied unchanged from the owner-supplied archives after inspecting the source sprites, sheets and included notices. Both official landing pages identify the matching packs as CC0. The official ZIP endpoints returned HTTP 403 from the verification environment, so direct download hashes could not be cross-checked. Scaling, tinting, tiling, clipping and animation occur in Godot. The fallback 1-Bit pack, standalone SVG and attached visual references were unused.

## Mission 05 audio

All ten OGGs under `assets/audio/` are unchanged source files. Godot applies loop and gain settings at playback. Project Utopia was downloaded from its author-uploaded OpenGameArt page. Kenney's official ZIP endpoints returned HTTP 403, so the nine effects and the matching pack license notices come from a [pinned public redistribution](https://github.com/OmniTender-Systems/game-audio-assets/tree/378269191f4219775f113d52dcf7ce7d5c810b5f/vendor/kenney).

| Creator and source | Original filenames and use |
| --- | --- |
| congusbongus, [Project Utopia (seamless loop)](https://opengameart.org/content/project-utopia-seamless-loop), CC0, August 25, 2015 | `Project Utopia_0.ogg` → `utopia.ogg`, music |
| Kenney, [Digital Audio](https://kenney.nl/assets/digital-audio), CC0 | `phaseJump2.ogg` jump, `powerUp5.ogg` echo placement, `lowDown.ogg` death, `highUp.ogg` respawn, `lowThreeTone.ogg` eviction |
| Kenney, [Impact Sounds](https://kenney.nl/assets/impact-sounds), CC0 | `impactMetal_medium_003.ogg` spring launch |
| Kenney, [Interface Sounds](https://kenney.nl/assets/interface-sounds), CC0 | `click_001.ogg` menu activation |
| Kenney, [Music Jingles](https://kenney.nl/assets/music-jingles), CC0 | `jingles_NES04.ogg` room completion, `jingles_NES00.ogg` campaign completion |

The Kenney filenames are prefixed with their pack names in the project. Keep these notices, the upstream MIT notice, and Godot notices with release materials as applicable.
