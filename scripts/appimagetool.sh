#!/usr/bin/env bash
set -euo pipefail

# Fastforge 0.6.12 forces ARCH=x86_64, so restore the native packaging target.
native_arch=$(uname -m)
case "$native_arch" in
  x86_64|aarch64) export ARCH="$native_arch" ;;
  *) echo "Unsupported AppImage architecture: $native_arch" >&2; exit 64 ;;
esac

# Fastforge bundles the build host's libraries. These must come from the user's
# system, matching its graphics driver and glibc; a partial copy breaks OpenGL.
for argument in "$@"; do
  [[ -d "$argument/usr/lib" ]] || continue
  for library in libEGL libGLdispatch libdrm libgbm libX11-xcb libxcb-dri3 \
    libstdc++ librt libmvec; do
    rm -f "$argument/usr/lib/$library".so*
  done
done
exec "${STASHFLOW_APPIMAGETOOL:-/usr/local/lib/stashflow/appimagetool}" "$@"
