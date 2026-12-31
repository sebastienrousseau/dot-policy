#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 OR MIT
# Copyright (c) 2026 Sebastien Rousseau
#
# build.sh --version X.Y.Z [--output DIR] [--targets "os/cpu ..."]
#
# Builds dot-policy for each target into DIR (default: dist), one archive each, with
# its manual page and the licence texts of what is in it, and SHA256SUMS. The same commit gives the
# same bytes on every computer.
set -euo pipefail

NAME=dot-policy
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION=""
OUT_DIR=dist
TARGETS="linux/amd64 linux/arm64 darwin/amd64 darwin/arm64 windows/amd64 windows/arm64"

_fail() {
  printf 'build.sh: %s\n' "$1" >&2
  exit "${2:-1}"
}

_parse_args() {
  while (($# > 0)); do
    case "$1" in
      --version) VERSION="${2:-}" ;;
      --output) OUT_DIR="${2:-}" ;;
      --targets) TARGETS="${2:-}" ;;
      *) _fail "unknown option: $1" 2 ;;
    esac
    (($# > 1)) || _fail "$1 needs a value" 2
    shift 2
  done
  [[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || _fail "--version X.Y.Z is required" 2
}

_compile() (
  cd "$ROOT"
  CGO_ENABLED=0 GOOS="$1" GOARCH="$2" GOROOT="" GOTOOLCHAIN=local \
    go build -trimpath -buildvcs=false -ldflags="-s -w -X main.version=${VERSION}" -o "$3" .
)

# _modules <os> <cpu>: each module in the program, and its folder.
_modules() (
  cd "$ROOT"
  CGO_ENABLED=0 GOOS="$1" GOARCH="$2" GOROOT="" GOTOOLCHAIN=local go list -deps \
    -f '{{with .Module}}{{if not .Main}}{{.Path}}@{{.Version}} {{.Dir}}{{end}}{{end}}' .
)

# _licence_files <folder>: the licence and notice files in it or, where it has
# none, the README that states its licence.
_licence_files() {
  local file found=0
  for file in "$1"/LICENSE* "$1"/LICENCE* "$1"/COPYING* "$1"/NOTICE* "$1"/THIRD-PARTY*; do
    [[ -f "$file" ]] || continue
    found=1
    printf '%s\n' "$file"
  done
  [[ "$found" -eq 1 ]] || grep -liE '^#+ *licen[cs]e' "$1"/README* 2>/dev/null
}

# _licence_texts <name> <folder>: those files' text. One without any stops the
# build: its terms would go unsaid.
_licence_texts() {
  local file files
  files="$(_licence_files "$2")" || {
    printf 'build.sh: no licence text in %s\n' "$1" >&2
    return 1
  }
  while IFS= read -r file; do
    printf '\n==== %s: %s ====\n\n' "$1" "${file##*/}"
    cat "$file"
  done <<<"$files"
}

# _add_licences <os> <cpu> <folder>
_add_licences() {
  local modules name dir out="$3/THIRD-PARTY-LICENSES.txt"
  install -m 0644 "$ROOT/LICENSE-APACHE" "$ROOT/LICENSE-MIT" "$3/"
  modules="$(_modules "$1" "$2" | sed '/^$/d' | LC_ALL=C sort -u)"
  printf 'This program contains the Go standard library and these modules.\n' >"$out"
  _licence_texts "Go standard library" "$(GOROOT="" GOTOOLCHAIN=local go env GOROOT)" >>"$out"
  while read -r name dir; do
    [[ -z "$name" ]] || _licence_texts "$name" "$dir" >>"$out"
  done <<<"$modules"
  chmod 0644 "$out"
}

# _archive <folder> <file>: the folder's files, sorted, with no owner, one date
# and plain modes. gzip makes the bytes, not Python: its zlib differs.
_archive() {
  python3 - "$1" <<'PY' | gzip -n -9 >"$2"
import pathlib, sys, tarfile

with tarfile.open(fileobj=sys.stdout.buffer, mode="w|", format=tarfile.GNU_FORMAT) as tf:
    for entry in sorted(pathlib.Path(sys.argv[1]).iterdir(), key=lambda p: p.name):
        ti = tf.gettarinfo(str(entry), arcname=entry.name)
        ti.uid = ti.gid = 0
        ti.uname = ti.gname = ""
        ti.mtime = 315532800
        ti.mode = 0o755 if ti.mode & 0o100 else 0o644  # not the builder's umask
        with entry.open("rb") as f:
            tf.addfile(ti, f)
PY
}

_build_target() {
  local goos="${1%/*}" goarch="${1#*/}" exe="" name
  name="$NAME-$VERSION-$goos-$goarch"
  [[ "$goos" != windows ]] || exe=.exe
  mkdir -p "$work/$name"
  _compile "$goos" "$goarch" "$work/$name/$NAME$exe"
  _add_licences "$goos" "$goarch" "$work/$name"
  sed "s/@VERSION@/$VERSION/" "$ROOT/man/$NAME.1" >"$work/$name/$NAME.1"
  chmod 0644 "$work/$name/$NAME.1"
  _archive "$work/$name" "$OUT_DIR/$name.tar.gz"
  printf 'built %s\n' "$OUT_DIR/$name.tar.gz"
}

main() {
  local target tool
  _parse_args "$@"
  for tool in go python3 gzip; do
    command -v "$tool" >/dev/null || _fail "$tool is not on PATH"
  done
  mkdir -p "$OUT_DIR"
  # work is global: the trap runs after main has returned.
  work="$(mktemp -d "${TMPDIR:-/tmp}/$NAME-build.XXXXXX")"
  trap 'rm -rf "${work:?}"' EXIT
  for target in $TARGETS; do _build_target "$target"; done
  cd "$OUT_DIR"
  if command -v sha256sum >/dev/null; then
    sha256sum "$NAME-$VERSION"-*.tar.gz >SHA256SUMS
  else
    shasum -a 256 "$NAME-$VERSION"-*.tar.gz >SHA256SUMS
  fi
}

main "$@"
