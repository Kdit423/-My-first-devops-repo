#!/usr/bin/env bash
set -euo pipefail

version=$(sed -n 's/^const Version = "\([0-9.]*\)"$/\1/p' main.go)
test -n "$version"
package_root=$(mktemp -d)
trap 'rm -rf "$package_root"' EXIT
mkdir -p "$package_root/DEBIAN" "$package_root/usr/bin" dist

GOOS=linux GOARCH=amd64 CGO_ENABLED=0 go build -trimpath -o "$package_root/usr/bin/syspulse" main.go
cat > "$package_root/DEBIAN/control" <<CONTROL
Package: syspulse
Version: $version
Section: utils
Priority: optional
Architecture: amd64
Maintainer: DevOps Student <devops@example.com>
Description: Lightweight CLI tool for a system health snapshot
 Reads /proc and reports uptime, load average and memory info.
CONTROL

package="dist/syspulse_${version}_amd64.deb"
dpkg-deb --build --root-owner-group "$package_root" "$package"
dpkg-deb --info "$package"
dpkg-deb --contents "$package"
if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
  printf 'package=%s\nversion=%s\n' "$package" "$version" >> "$GITHUB_OUTPUT"
fi
