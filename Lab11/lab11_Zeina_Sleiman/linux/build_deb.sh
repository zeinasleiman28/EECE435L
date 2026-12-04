#!/usr/bin/env bash
# Builds helloworld with gcc and packages it as helloworld_Zeina_Sleiman.deb.
# Run inside WSL Ubuntu from this folder:  bash build_deb.sh
#
# The package tree is staged in $HOME, not on /mnt/c: files on the Windows
# drive show up with mode 777, and dpkg-deb refuses a DEBIAN dir with that mode.
set -euo pipefail

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"
LAB_DIR="$(dirname "$SRC_DIR")"
STAGE="$HOME/lab11_build/myapp"

command -v gcc >/dev/null || { echo "gcc missing: sudo apt install gcc"; exit 1; }

# 1. Compile
rm -rf "$HOME/lab11_build"
mkdir -p "$HOME/lab11_build"
gcc -Wall -o "$HOME/lab11_build/helloworld" "$SRC_DIR/helloworld.c"
"$HOME/lab11_build/helloworld"

# 2. Directory structure
mkdir -p "$STAGE/DEBIAN"
mkdir -p "$STAGE/usr/local/bin"
mkdir -p "$STAGE/usr/share/doc/myapp"

# 3. Binary, README and user guide
cp "$HOME/lab11_build/helloworld" "$STAGE/usr/local/bin/"
cp "$LAB_DIR/README.md"      "$STAGE/usr/share/doc/myapp/"
cp "$LAB_DIR/user_guide.txt" "$STAGE/usr/share/doc/myapp/"

# 4. Control file (metadata)
cp "$SRC_DIR/control" "$STAGE/DEBIAN/control"

# Permissions dpkg expects
find "$STAGE" -type d -exec chmod 755 {} +
find "$STAGE" -type f -exec chmod 644 {} +
chmod 755 "$STAGE/usr/local/bin/helloworld"

# 5. Build (dpkg-deb -b is the same as --build)
dpkg-deb -b --root-owner-group "$STAGE" "$HOME/lab11_build/helloworld_Zeina_Sleiman.deb"
cp "$HOME/lab11_build/helloworld_Zeina_Sleiman.deb" "$LAB_DIR/"

echo
dpkg-deb -I "$LAB_DIR/helloworld_Zeina_Sleiman.deb"
dpkg-deb -c "$LAB_DIR/helloworld_Zeina_Sleiman.deb"
