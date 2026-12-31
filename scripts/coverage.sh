#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 OR MIT
# Copyright (c) 2026 Sebastien Rousseau
#
# coverage.sh PERCENT: the tests, and the lines they run in the program itself
# and in the copies of it that they start. Fails below PERCENT.
set -euo pipefail

[[ "${1:-}" =~ ^[0-9.]+$ ]] || {
  echo "usage: coverage.sh PERCENT" >&2
  exit 2
}
cd "$(dirname "${BASH_SOURCE[0]}")/.."
DOT_GO_COVERAGE="$(mktemp -d "${TMPDIR:-/tmp}/go-coverage.XXXXXX")"
export DOT_GO_COVERAGE
trap 'rm -rf "${DOT_GO_COVERAGE:?}"' EXIT
go test -covermode=atomic -coverpkg=./... ./... -args -test.gocoverdir="$DOT_GO_COVERAGE"
go tool covdata textfmt -i="$DOT_GO_COVERAGE" -o=cov.out
go tool cover -func=cov.out | awk -v least="$1" '
  $NF != "100.0%" { print }
  /^total:/ { got = $NF; sub(/%/, "", got); found = 1 }
  END { exit !(found && got + 0 >= least + 0) }'
