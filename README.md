# Camoufox GeckoView

GeckoView built from Mozilla source with the Camoufox fingerprint patches
ported to Android, plus a set of Android-specific adaptations (touch
masquerade, file-based config, bundled open fonts, desktop viewport).

This repository publishes the engine modifications required by the MPL-2.0 and
makes the build reproducible. The Mobautom app consumes the resulting AAR.

| Item | Value |
|---|---|
| Firefox source | `mozilla-release` @ `FIREFOX_150_0_2_RELEASE` (150.0.2) |
| Camoufox patches | `CloverLabsAI/camoufox` @ `2848aa19fe4fdc011445c62039de1cef79791275` |
| Target | Android `aarch64`, release build |
| Artifact | `org.mozilla.geckoview:geckoview-default-omni` |

## Layout

```text
patches/00-upstream-camoufox/   24 upstream Camoufox patches, unmodified
patches/10-android-adaptations.patch
                                our changes on top of the upstream set
patches/11-worker-languages.patch
                                keep worker navigator.language(s) coherent
patches/12-font-profiles.patch
                                font aliases, hidden source fonts and generic maps
patches/13-desktop-api-stubs.patch
                                expose the ServiceWorker/Push constructor set
patches/14-system-colors.patch
                                identity-driven ui.* system colors
patches/15-printable-keydown.patch
                                native printable keydown with scan codes
camoucfg/                       MaskConfig/json/MouseTrajectories headers
fonts/                          open fonts bundled for the Linux identity
webgl/                          fpgen WebGL profiles (Windows, macOS, Linux)
mozconfig                       the exact build configuration
scripts/build.sh                replay everything and build the AAR
```

## Build

Tested on macOS Apple Silicon (M2, 24 GB). Linux and other hosts should work
with the equivalent toolchain.

### Prerequisites

- Xcode command line tools.
- Homebrew: `mercurial`, `ccache`.
- Rust toolchain, and `cbindgen` **0.29.1**:

  ```bash
  cargo install cbindgen --version 0.29.1 --locked
  ```

  Homebrew's newer cbindgen generates a broken `webrender_ffi_generated.h`.
- A Firefox build environment: clone the source once, then bootstrap it:

  ```bash
  hg clone --stream -u FIREFOX_150_0_2_RELEASE \
    https://hg.mozilla.org/releases/mozilla-release ../mozilla-camoufox
  cd ../mozilla-camoufox
  ./mach bootstrap --application-choice="GeckoView/Firefox for Android"
  ```

### Run

```bash
./scripts/build.sh
```

The script applies the upstream patches, copies `camoucfg/` and `fonts/`,
applies `10-android-adaptations.patch` and `11-worker-languages.patch`,
installs the `mozconfig`, runs `./mach build` and publishes the AAR to
`mavenLocal`.

Use `./scripts/build.sh --fresh` to delete and re-clone the source tree first
(destructive).

Expected result after the first full build (about 35 minutes on an M2):

```text
obj-aarch64-unknown-linux-android/gradle/maven/org/mozilla/geckoview/geckoview-default-omni/<version>/
```

## Android adaptations

`10-android-adaptations.patch` contains:

- `camoucfg/MaskConfig.hpp`: read `<app files dir>/camoufox.json` as a fallback.
  GeckoView content processes do not inherit the app environment, so the
  environment variable alone only reaches the parent process.
- `dom/base/Navigator.cpp`: `navigator.languages`, `maxTouchPoints` and
  `buildID` read from the identity.
- `dom/workers/WorkerNavigator.cpp`: `navigator.language` and
  `navigator.languages` read the same identity, so main-thread and worker
  fingerprint values cannot diverge.
- `dom/base/ScreenOrientation.cpp`: orientation derived from the configured
  screen size.
- `dom/canvas/ClientWebGLContext.cpp`: `gl.RENDERER` reports the configured GPU.
- `dom/events/TouchEvent.cpp`, `dom/events/PointerEvent.cpp`: desktop identities
  hide touch events and report `pointerType = "mouse"`.
- `layout/style/nsMediaFeatures.cpp`: desktop identities report
  `pointer: fine` and `hover: hover`.
- `layout/base/nsLayoutUtils.cpp`: CSS system fonts (`caption`, `icon`, `menu`,
  `message-box`, `small-caption`, `status-bar`) follow the configured identity
  instead of the Android default font.
- `dom/events/moz.build`: add the `/camoucfg` include directory.
- `modules/libpref/init/StaticPrefList.yaml`: `browser.viewport.desktopWidth`
  is 1280.
- `mobile/android/moz.configure`: bundle fonts (`MOZ_ANDROID_EXCLUDE_FONTS`
  defaults to false).
- `mobile/android/fonts/moz.build`: declare the bundled open fonts.
- `js/public/Date.h`, `js/src/vm/DateTime.cpp`, `js/src/vm/DateTime.h`:
  adapt the timezone patch to Firefox 150 (per-realm support moved upstream).
- `mobile/android/geckoview_example/.../GeckoViewActivity.java`: accept a
  `camou_config_path` intent extra for fingerprint testing.

## Fonts

Only open fonts are bundled: Arimo, Cousine, Tinos (Apache-2.0), Selawik,
Carlito, Caladea, Gelasio and Inter (OFL-1.1), DejaVu Sans/Mono (Bitstream
Vera / DejaVu) and Twemoji Mozilla (CC BY 4.0). The Linux identity exposes these
open families directly. The Windows and macOS identities expose OS font names
backed by these open families through engine-level aliases. Windows and macOS
system fonts remain proprietary and are not bundled. See
[fonts/NOTICE.md](fonts/NOTICE.md).

## WebGL profiles

`webgl/*.json` are generated from Camoufox's `pythonlib/camoufox/webgl/webgl_data.db`
at the pinned commit. They contain the real Firefox parameter maps and
extension lists for a Windows NVIDIA GTX 980, an Apple M1 and an Intel HD 400.
See [webgl/README.md](webgl/README.md).

## License

The modifications and scripts in this repository are released under the
Mozilla Public License 2.0. See [LICENSE](LICENSE). Files derived from Firefox
or Camoufox remain under their original licenses; bundled fonts keep their own
licenses.
