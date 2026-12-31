# Third-party notices

## Bundled code and fonts

| Component | Revision or version | License and notice |
| --- | --- | --- |
| Soda | `164fdc917dee7b674474a414c08236a37782a582` | MIT; [`vendor/soda/LICENSE`](vendor/soda/LICENSE) |
| raylib-miniscript | `faddc0012c928298a24af471cd0e8fe2b0167e68` | MIT; [`vendor/raylib-miniscript/LICENSE`](vendor/raylib-miniscript/LICENSE) |
| raylib | Included by raylib-miniscript | zlib; [`vendor/raylib-license.txt`](vendor/raylib-license.txt) |
| MiniScript | Included by raylib-miniscript | MIT; [`vendor/miniscript-license.txt`](vendor/miniscript-license.txt) |
| miniz | Included by raylib-miniscript | MIT; [`vendor/miniz-license.txt`](vendor/miniz-license.txt) |
| Nunito | Google Fonts project; upstream revision not recorded with these copies | SIL Open Font License 1.1; [`src/Nunito-OFL.txt`](src/Nunito-OFL.txt) |
| Lilita One | Google Fonts project; upstream revision not recorded with this copy | SIL Open Font License 1.1; [`src/Lilita-OFL.txt`](src/Lilita-OFL.txt) |

Nunito source: [Google Fonts Nunito repository](https://github.com/googlefonts/nunito) and [Google Fonts specimen](https://fonts.google.com/specimen/Nunito). `src/Nunito.ttf` is the bundled variable font. `assets/NunitoHeavy.ttf` is a static weight-900 instance derived from that font; its internal name records `Nunito ExtraLight`, so the `NunitoHeavy.ttf` filename describes its use/weight setting, not its embedded family/style metadata. The same two font files are present in the sibling game repositories. Lilita One source: [Google Fonts Lilita One repository](https://github.com/googlefonts/lilitaone) and [Google Fonts specimen](https://fonts.google.com/specimen/Lilita+One); `src/LilitaOne-Regular.ttf` is included with its OFL notice.

## Game media

The Kenney GLB models and textures in `packs/city-commercial`, `packs/city-roads`, `packs/city-suburban`, `packs/pirate`, and `packs/train-kit` remain under the packs' included CC0 notices. The selected interface effects remain under the included CC0 notice at `packs/interface/License.txt`. Their source pages, exact archive URLs and archive SHA-256 values are recorded in [`packs/README.md`](packs/README.md).

The rendered images in `assets/district.png`, `assets/sunset.png`, `assets/night.png`, `assets/panorama.png`, and `assets/car1.png` through `assets/car3.png` contain original scene composition and arrangement by Omar Motion. Those original contributions are licensed CC BY 4.0, with attribution to **Omar Motion — Last Tram Loop** and a link to this repository and [the license](https://creativecommons.org/licenses/by/4.0/). The Kenney models and textures used to make the images remain CC0; the CC BY 4.0 notice does not replace or narrow their CC0 terms. Interface sounds remain CC0, and fonts retain OFL 1.1. No exclusive rights are claimed over these third-party assets.

The game source code is MIT licensed in [`LICENSE`](LICENSE). These separate notices apply to bundled third-party code, fonts, source media and the original rendered scene compositions as described above.
