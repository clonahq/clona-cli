#!/usr/bin/env sh
#
# Clona CLI installer.
#
# Usage:
#   curl -fsSL https://github.com/clonahq/clona-cli/releases/latest/download/install.sh | sh
#   curl -fsSL https://github.com/clonahq/clona-cli/releases/latest/download/install.sh | sh -s -- --version v0.1.0 --prefix "$HOME/.local/bin"
#
# Flags / env:
#   --version <tag>      (or $CLONA_VERSION) pin a release tag. Default: latest.
#   --prefix <dir>       install directory. Default: /usr/local/bin (falls back to $HOME/.local/bin).
#   --dest <path>        explicit binary path (overrides --prefix).
#   --base-url <url>     (or $CLONA_DOWNLOAD_BASE) where the releases are served. Default: GitHub releases.
#   --no-verify          skip sha256 checksum verification (not recommended).
set -eu

# Releases are laid out as <base>/latest/download/<asset> and <base>/download/<tag>/<asset>.
DOWNLOAD_BASE="${CLONA_DOWNLOAD_BASE:-https://github.com/clonahq/clona-cli/releases}"
VERSION="${CLONA_VERSION:-}"
PREFIX="${PREFIX:-/usr/local/bin}"
DEST=""
VERIFY=1

while [ "$#" -gt 0 ]; do
  case "$1" in
    --version)   VERSION="$2"; shift 2 ;;
    --prefix)    PREFIX="$2"; shift 2 ;;
    --dest)      DEST="$2"; shift 2 ;;
    --base-url)  DOWNLOAD_BASE="$2"; shift 2 ;;
    --no-verify) VERIFY=0; shift ;;
    -h|--help)   sed -n '3,15p' "$0"; exit 0 ;;
    *)           echo "unknown flag: $1" >&2; exit 2 ;;
  esac
done

info()  { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
fatal() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

os=$(uname -s | tr '[:upper:]' '[:lower:]')
arch=$(uname -m)
case "$arch" in
  x86_64|amd64)  arch=amd64 ;;
  aarch64|arm64) arch=arm64 ;;
  *) fatal "unsupported CPU architecture: $arch" ;;
esac

case "$os" in
  linux|darwin) asset="clona-${os}-${arch}.tar.gz" ;;
  *) fatal "unsupported OS: $os" ;;
esac

if [ -z "$VERSION" ] || [ "$VERSION" = "latest" ]; then
  base="${DOWNLOAD_BASE}/latest/download"
  VERSION="latest"
else
  base="${DOWNLOAD_BASE}/download/${VERSION}"
fi

fetch() {
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$1" -o "$2"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$2" "$1"
  else
    fatal "curl or wget is required"
  fi
}

sha256_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    fatal "sha256sum or shasum is required for verification"
  fi
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

info "downloading ${asset} (${VERSION}) from ${DOWNLOAD_BASE}"
fetch "${base}/${asset}" "${tmp}/${asset}"

if [ "$VERIFY" = "1" ]; then
  fetch "${base}/checksums.txt" "${tmp}/checksums.txt"
  expected=$(awk -v f="$asset" '$2 == f || $2 == ("*" f) { print $1; exit }' "${tmp}/checksums.txt")
  [ -n "$expected" ] || fatal "checksum for ${asset} not found in checksums.txt"
  actual=$(sha256_file "${tmp}/${asset}")
  [ "$actual" = "$expected" ] || fatal "checksum mismatch for ${asset} (expected ${expected}, got ${actual})"
  info "sha256 verified"
fi

tar -xzf "${tmp}/${asset}" -C "$tmp"
[ -f "${tmp}/clona" ] || fatal "archive ${asset} did not contain clona binary"

if [ -z "$DEST" ]; then
  if [ ! -w "$PREFIX" ] 2>/dev/null; then
    PREFIX="${HOME}/.local/bin"
  fi
  mkdir -p "$PREFIX"
  DEST="${PREFIX}/clona"
else
  mkdir -p "$(dirname "$DEST")"
fi

chmod 0755 "${tmp}/clona"
mv -f "${tmp}/clona" "$DEST"
info "installed clona to ${DEST}"
