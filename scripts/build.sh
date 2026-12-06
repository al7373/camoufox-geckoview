#!/usr/bin/env bash
#
# Rebuild the Camoufox GeckoView engine from a pinned Firefox release.
#
#   ./scripts/build.sh            build in ../mozilla-camoufox (reused if present)
#   ./scripts/build.sh --fresh    delete and re-clone the source tree first
#
# The script is intentionally explicit: every step can be read and replayed by
# hand if something fails.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="${SRC:-$ROOT/../mozilla-camoufox}"
TAG="${TAG:-FIREFOX_150_0_2_RELEASE}"
UPSTREAM="$ROOT/patches/00-upstream-camoufox"
ADAPT="$ROOT/patches/10-android-adaptations.patch"
WORKER_LANGUAGES="$ROOT/patches/11-worker-languages.patch"
FONT_PROFILES="$ROOT/patches/12-font-profiles.patch"
DESKTOP_API_STUBS="$ROOT/patches/13-desktop-api-stubs.patch"
SYSTEM_COLORS="$ROOT/patches/14-system-colors.patch"
PRINTABLE_KEYDOWN="$ROOT/patches/15-printable-keydown.patch"
PER_CONTEXT_IDENTITY="$ROOT/patches/16-per-context-identity.patch"
FIREFOX_REPO="https://hg.mozilla.org/releases/mozilla-release"

if [[ "${1:-}" == "--fresh" ]]; then
  echo "Removing $SRC"
  rm -rf "$SRC"
fi

for tool in hg patch; do
  command -v "$tool" >/dev/null || { echo "missing tool: $tool" >&2; exit 1; }
done

if [[ ! -d "$SRC/.hg" ]]; then
  echo "Cloning $FIREFOX_REPO at $TAG into $SRC"
  hg clone --stream -u "$TAG" "$FIREFOX_REPO" "$SRC"
fi

cd "$SRC"

if [[ -n "$(hg status -mard 2>/dev/null)" ]]; then
  echo "The source tree has tracked changes." >&2
  echo "Use --fresh, or revert them before rebuilding." >&2
  exit 1
fi

echo "Applying upstream Camoufox patches"
for patch_file in "$UPSTREAM"/*.patch; do
  if ! patch -p1 --forward -l --binary -i "$patch_file" >/dev/null 2>&1; then
    case "$(basename "$patch_file")" in
      timezone-spoofing.patch)
        # Two hunks already exist upstream in Firefox 150; the adaptation
        # patch supplies the missing declaration.
        rm -f js/public/Date.h.rej js/public/Date.h.orig \
              js/src/vm/Realm.cpp.rej js/src/vm/Realm.cpp.orig
        ;;
      *)
        echo "patch failed: $patch_file" >&2
        exit 1
        ;;
    esac
  fi
done

echo "Copying camoucfg headers and open fonts"
mkdir -p camoucfg
cp -R "$ROOT/camoucfg/." camoucfg/
cp "$ROOT"/fonts/*.ttf mobile/android/fonts/

echo "Applying Android adaptations"
patch -p1 -i "$ADAPT"

echo "Applying worker language consistency"
patch -p1 -i "$WORKER_LANGUAGES"

echo "Applying font profile support"
patch -p1 -i "$FONT_PROFILES"

echo "Applying desktop API stubs"
patch -p1 -i "$DESKTOP_API_STUBS"

echo "Applying system color overrides"
patch -p1 -i "$SYSTEM_COLORS"

echo "Applying printable native keydown support"
patch -p1 -i "$PRINTABLE_KEYDOWN"

echo "Applying per-context identity support"
patch -p1 -i "$PER_CONTEXT_IDENTITY"

echo "Installing mozconfig"
cp "$ROOT/mozconfig" mozconfig

echo "Building GeckoView (this takes about 35 minutes on an M2)"
./mach build

OBJ="$SRC/obj-aarch64-unknown-linux-android"
MAVEN="$OBJ/gradle/maven/org/mozilla/geckoview/geckoview-default-omni"
VERSION="$(ls "$MAVEN" | sort -V | tail -1)"

echo "Publishing $VERSION to mavenLocal"
mkdir -p "$HOME/.m2/repository/org/mozilla/geckoview"
cp -R "$OBJ/gradle/maven/org/mozilla/geckoview/." \
      "$HOME/.m2/repository/org/mozilla/geckoview/"

echo
echo "Built GeckoView $VERSION"
echo "In mob-autom, set gradle/libs.versions.toml:"
echo "  geckoview = \"$VERSION\""
echo "  geckoview-arm64 = { module = \"org.mozilla.geckoview:geckoview-default-omni\", version.ref = \"geckoview\" }"
echo "Then rebuild the app with --refresh-dependencies."

cat <<'EOF'

Reproducibility check (informational): with hg 7.2.5 the replayed tree matches
the reference diff hash a9984e73... when running:

    hg diff --nodates | shasum -a 256

EOF
