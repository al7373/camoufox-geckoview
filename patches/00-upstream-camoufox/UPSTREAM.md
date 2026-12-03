# Upstream Camoufox patches

Source: <https://github.com/CloverLabsAI/camoufox>
Commit: `2848aa19fe4fdc011445c62039de1cef79791275`
Upstream Firefox base: 150.0.2 (`upstream.sh` in the Camoufox repository)

The 24 patches in this directory are copied **unmodified** from Camoufox's
`patches/` directory. They target the shared Gecko engine (navigator, screen,
WebGL, canvas, fonts, audio, timezone, WebRTC, network headers, geolocation,
battery, media devices) and compile for Android.

Not included, because GeckoView builds `mobile/android` and does not need the
desktop application or Playwright automation:

- `0-playwright.patch`, `1-leak-fixes.patch`
- `browser-init.patch`, `disable-extension-newtab.patch`, `pin-addons.patch`,
  `config.patch`, `no-search-engines.patch`,
  `windows-theming-bug-modified.patch`, `macos-sandbox-crash-fix.patch`
- `patches/playwright/`, `patches/librewolf/`, `patches/ghostery/`

They are applied in alphabetical order, like Camoufox's `scripts/patch.py`.

`timezone-spoofing.patch` is expected to report two rejects in this tree:
`js/public/Date.h` and `js/src/vm/Realm.cpp`. Firefox 150 already carries the
per-realm timezone implementation, and the missing declaration is restored by
`../10-android-adaptations.patch`. The build script tolerates this specific
reject and removes the resulting `.rej`/`.orig` files.
