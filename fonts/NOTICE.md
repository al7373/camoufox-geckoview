# Bundled fonts

Only open fonts are shipped. They are copied into
`mobile/android/fonts/` by `scripts/build.sh` and packaged by Gecko into
`res/fonts/` inside `omni.ja`.

| Files | Family | License |
|---|---|---|
| `Arimo-{Regular,Bold,Italic,BoldItalic}.ttf` | Arimo | Apache License 2.0 |
| `Cousine-{Regular,Bold,Italic,BoldItalic}.ttf` | Cousine | Apache License 2.0 |
| `Tinos-{Regular,Bold,Italic,BoldItalic}.ttf` | Tinos | Apache License 2.0 |
| `Caladea-{Regular,Bold,Italic,BoldItalic}.ttf` | Caladea | OFL 1.1 |
| `Carlito-{Regular,Bold,Italic,BoldItalic}.ttf` | Carlito | OFL 1.1 |
| `DejaVuSans{,-Bold,-Oblique,-BoldOblique}.ttf` | DejaVu Sans | Bitstream Vera / DejaVu |
| `DejaVuSansMono{,-Bold,-Oblique,-BoldOblique}.ttf` | DejaVu Sans Mono | Bitstream Vera / DejaVu |
| `Gelasio[wght].ttf`, `Gelasio-Italic[wght].ttf` | Gelasio | OFL 1.1 |
| `Inter[opsz,wght].ttf`, `Inter-Italic[opsz,wght].ttf` | Inter | OFL 1.1 |
| `selawk{,b,l,sb,sl}.ttf` | Selawik | OFL 1.1 |
| `TwemojiMozilla.ttf` | Twemoji Mozilla | CC BY 4.0 |

Arimo, Cousine and Tinos are the Chrome OS core fonts (metric-compatible with
Arial, Courier New and Times New Roman). They are taken from the Tor Browser
font bundle shipped by Camoufox.

Carlito, Caladea and Selawik provide metric-compatible approximations for
Calibri, Cambria and Segoe UI. Gelasio approximates Georgia. Inter approximates
macOS system fonts such as San Francisco; it is **not** metric-compatible.
DejaVu Sans/Mono provide broad script coverage and approximate Verdana,
Tahoma, Menlo and Monaco.

Twemoji Mozilla is built by Mozilla from Twitter's Twemoji artwork:
<https://github.com/mozilla/twemoji-colr>. The emoji artwork is licensed under
CC BY 4.0, copyright Twitter, Inc. and other contributors.

License texts:

- [LICENSE-APACHE-2.0.txt](LICENSE-APACHE-2.0.txt)
- [LICENSE-CC-BY-4.0.txt](LICENSE-CC-BY-4.0.txt)
- [LICENSE-OFL-1.1.txt](LICENSE-OFL-1.1.txt)
- [LICENSE-DEJAVU.txt](LICENSE-DEJAVU.txt)

Charis SIL Compact (OFL-1.1) is already part of the GeckoView source tree and is
not redistributed from this repository.

Windows and macOS system fonts are proprietary and are intentionally **not**
bundled. The Windows and macOS identities expose OS font names backed by the
open families above; glyph shapes are not identical to the proprietary fonts.
