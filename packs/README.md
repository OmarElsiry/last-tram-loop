# Third-party game media

This inventory covers the third-party media shipped in `packs/` and the fonts used by the game. Kenney packs and selected sound effects are CC0 1.0, with original license notices retained beside the bundled files. The archive hashes identify the downloaded source ZIPs. Selected extracted model and texture files were checked against their source archives and are byte-identical; source geometry, materials, textures and sound files were not altered.

## Kenney 3D packs

Creator and optional credit: **Kenney** (Kenney.nl). The Train Kit notice also lists **Guus Vermeulen** and **Tony Schaer** as additional credits. Each pack's included notice identifies CC0 1.0 and says credit is optional.

| Pack version | Source page | Downloaded archive | Original archive SHA-256 |
| --- | --- | --- | --- |
| City Kit Commercial 2.1 | [Kenney](https://kenney.nl/assets/city-kit-commercial) | [kenney_city-kit-commercial_2.1.zip](https://opengameart.org/sites/default/files/kenney_city-kit-commercial_2.1.zip) | `f8b09b081c2bb88bcc126e2dec1cb40fd0dad7e7e591b6c26aaefe96fb35276b` |
| City Kit Roads 2.2 | [Kenney](https://kenney.nl/assets/city-kit-roads) | [kenney_city-kit-roads_2.2.zip](https://opengameart.org/sites/default/files/kenney_city-kit-roads_2.2.zip) | `374a4552115cbd11b4ec5c930ee31a533562dc78a09af249a655d03f7ea3b959` |
| City Kit Suburban 2.0 | [Kenney](https://kenney.nl/assets/city-kit-suburban) | [kenney_city-kit-suburban_2.0.zip](https://opengameart.org/sites/default/files/kenney_city-kit-suburban_2.0.zip) | `5869c35cf30b1c87bdb2d197b6d325eebadd2ef08ea27f04797e8e08d77a9a39` |
| Pirate Kit 2.1 | [Kenney](https://kenney.nl/assets/pirate-kit) | [kenney_pirate-kit_2.1.zip](https://opengameart.org/sites/default/files/kenney_pirate-kit_2.1.zip) | `667ed2caf92954ddb98f7b7cede831fe99ab75063c26b25e23d32715bee9c943` |
| Train Kit 1.1 | [Kenney](https://kenney.nl/assets/train-kit) | [kenney_train-kit_0.zip](https://opengameart.org/sites/default/files/kenney_train-kit_0.zip) | `cf50d77e8cbacbf38dd50826d4bce5392db8e4f67373d3c4e583b0ed0e474475` |

Selected files in the repository:

- `city-commercial/`: `building-a.glb` through `building-j.glb`; `building-skyscraper-a.glb`, `building-skyscraper-b.glb`, `building-skyscraper-e.glb`; `Textures/colormap.png`.
- `city-roads/`: `bridge-pillar-wide.glb`, `electricity-pole.glb`, `light-curved.glb`, `light-square.glb`, `road-bend-square.glb`, `road-bridge.glb`, `road-crossing.glb`, `road-crossroad.glb`, `road-intersection.glb`, `road-square.glb`, `road-straight.glb`, `tile-high.glb`, `tile-low.glb`, `traffic-light.glb`; `Textures/colormap.png`.
- `city-suburban/`: `building-type-a.glb`, `building-type-b.glb`, `building-type-c.glb`, `building-type-d.glb`, `building-type-e.glb`, `building-type-h.glb`, `building-type-i.glb`, `building-type-l.glb`, `building-type-m.glb`, `planter.glb`, `tree-large.glb`, `tree-small.glb`; `Textures/colormap.png`.
- `pirate/`: `barrel.glb`, `boat-row-large.glb`, `boat-row-small.glb`, `crate.glb`, `structure-platform-dock.glb`, `structure-platform.glb`; `Textures/colormap.png`.
- `train-kit/`: `railroad-straight.glb`, `track-detailed.glb`, `track.glb`, `train-tram-classic.glb`, `train-tram-modern.glb`, `train-tram-round.glb`; `Textures/colormap.png`.

`src/district.py` and `src/cover_scene.py` arrange models from the city, pirate and train kits; `src/vehicles.py` frames the three tram models. Placement, scale, rotation, camera, lighting and scene composition are original to this project. Kenney source geometry/materials and textures remain CC0. Omar Motion's original rendered scene composition/arrangement is CC BY 4.0, as described in [`../THIRD_PARTY_NOTICES.md`](../THIRD_PARTY_NOTICES.md).

## Interface sound effects

**Kenney, Interface Sounds 1.0** (2020), from [Kenney's pack page](https://kenney.nl/assets/interface-sounds) and [OpenGameArt release](https://opengameart.org/content/interface-sounds). Source archive: [kenney_interfaceSounds.zip](https://opengameart.org/sites/default/files/kenney_interfaceSounds.zip), SHA-256 `f2193d072726d6758a5f7871b2dcc54dcce0d5c35c6f0a62f92549b327c81232`. The retained `interface/License.txt` states CC0 1.0. Credit “Sound effects by Kenney (Kenney.nl), Interface Sounds 1.0, CC0 1.0” is optional.

Bundled Ogg files: `back_001.ogg`, `bong_001.ogg`, `click_001.ogg`, `drop_001.ogg`, `error_001.ogg`, `minimize_006.ogg`, `open_001.ogg`, `select_007.ogg`, `switch_004.ogg`, `tick_002.ogg`, `toggle_004.ogg`. Original names and bytes are unchanged; archive folder `Audio/` became local `interface/`. Per-file checksums are recorded in the contribution record at `outputs/paid-media/contributions/last-tram-loop/soundpack/SHA256SUMS` (not copied into this repository).

## Fonts

| File | Creator/source | Version and changes | Rights |
| --- | --- | --- | --- |
| `src/Nunito.ttf` | Nunito Project Authors; [Google Fonts repository](https://github.com/googlefonts/nunito), [specimen](https://fonts.google.com/specimen/Nunito) | Variable font; upstream revision is not recorded locally. Byte-identical to sibling game copies. | SIL OFL 1.1, [`src/Nunito-OFL.txt`](../src/Nunito-OFL.txt) |
| `assets/NunitoHeavy.ttf` | Derived from bundled Nunito | Static weight-900 instance. Internal name table still says “Nunito ExtraLight”; filename describes intended weight/use. | SIL OFL 1.1, [`src/Nunito-OFL.txt`](../src/Nunito-OFL.txt) |
| `src/LilitaOne-Regular.ttf` | Juan Montoreano; [Google Fonts repository](https://github.com/googlefonts/lilitaone), [specimen](https://fonts.google.com/specimen/Lilita+One) | Lilita One Regular; upstream revision is not recorded locally. Byte-identical to sibling game copies. | SIL OFL 1.1, [`src/Lilita-OFL.txt`](../src/Lilita-OFL.txt) |

Keep each font under OFL 1.1 with its copyright notice and license. Font source archives were not retained, so no original font-archive SHA-256 is available.

## Unused candidate archives

Other downloaded candidate archives in the contribution directory are not bundled game media: Kenney Tiny City, chabull's “Train” (CC BY 3.0), Kenney Nature Kit 2.1, and the separate archive named `Train.zip`. They are not used in the game's packs or rendered assets; their licenses do not apply to shipped media.

## Reproduce the scene renders

The supplied PNGs work as shipped. To render the same scenes again, use Python 3.11 with Blender's bpy 4.5 module and Pillow. With an isolated environment active, run these commands from the repository root on Linux or macOS.

```sh
python -m pip install 'bpy==4.5.*' Pillow
python src/cover_scene.py
python src/vehicles.py
python src/district.py
DISTRICT_TIME=sunset python src/district.py
DISTRICT_TIME=night python src/district.py
python src/build.py
```

The three district files use the same model placement and camera. The sun, ambient light, and street lighting change between shifts. The game cover crops the existing menu scene and adds the title in Lilita One. The other images in `docs/` are captures of the running game. Blender versions, sampling and platform can affect individual pixels.
