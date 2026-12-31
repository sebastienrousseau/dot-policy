<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->
<!-- Copyright (c) 2026 Sebastien Rousseau -->

# Development

You need the Go that `go.mod` names, or a later one.

## Each Check in CI, and How to Run It Here

| Check | Command |
| :--- | :--- |
| Format and vet | `gofmt -l .` prints nothing; `go vet ./...` |
| Tests with the race detector | `go test -race ./...` |
| Every line runs in a test (99.5% or more) | `scripts/coverage.sh 99.5` |
| Lint | `staticcheck ./...` and `golangci-lint run ./...` |
| Every benchmark | `go test -bench . -run '^$' ./...` |
| Made-up input | `go test -run '^$' -fuzz '^FuzzNAME$' -fuzztime 60s .` |
| Scripts | `shellcheck scripts/*.sh` |
| The version is the same everywhere | `scripts/version.sh check` |
| The release builds | `scripts/build.sh --version "$(scripts/version.sh)" --targets "linux/amd64"`, then `scripts/try.sh dist linux-amd64` |

CodeQL and Scorecard run on GitHub only.

## Release

The dot family has one version and releases together. [VERSION](VERSION) names it.

1. A pull request sets `VERSION` and adds its section to [CHANGELOG.md](CHANGELOG.md).
2. The owner pushes a signed tag `vX.Y.Z`.
3. [release.yml](.github/workflows/release.yml) compiles every archive two times on two computers, compares them byte for byte, starts the program on each system, signs the checksums and leaves a draft.
4. The release script of dotfiles publishes the drafts of the whole family.

By hand, or on a pull request that changes how a release is made, the same steps run without a draft.
