# dot-policy

The AI policy evaluator ([ADR-025](https://github.com/sebastienrousseau/dotfiles/blob/main/docs/adr/ADR-025-enforced-ai-policy.md)).
`dot cli hook check`, the pre-tool hook of Claude Code, Codex and Gemini CLI,
runs it with the tool call on stdin; it decides the call by the active mode's
rules in `~/.config/dotfiles/ai-policy.toml` and prints a denial in the form
that agent reads. On a prompt (`UserPromptSubmit`, `BeforeAgent`) the same
hook runs it again, and the policy's `[budget]` decides: it asks
`dot-ai-tui cost --spend` what was spent, and warns at 80% or blocks at 100%. Policy format: [docs/AI.md](https://github.com/sebastienrousseau/dotfiles/blob/main/docs/AI.md#enforced-policy).

## Install

With [dotfiles](https://github.com/sebastienrousseau/dotfiles) it is there already: `dot` installs the version it was tested with, after checking its signature. By itself, on macOS, Linux or Windows:

```sh
version=0.2.583 system=linux-amd64 # or linux-arm64, darwin-amd64, darwin-arm64, windows-amd64, windows-arm64
gh release download "v$version" --repo sebastienrousseau/dot-policy \
  --pattern "dot-policy-$version-$system.tar.gz" --pattern 'SHA256SUMS*'
```

## Check a Release

Before you unpack it. The first line checks who signed the checksums, the second your archive:

```sh
cosign verify-blob --bundle SHA256SUMS.sigstore.json \
  --certificate-identity "https://github.com/sebastienrousseau/dot-policy/.github/workflows/release.yml@refs/tags/v$version" \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com SHA256SUMS
sha256sum --ignore-missing -c SHA256SUMS
mkdir -p ~/.local/bin && tar -xzf "dot-policy-$version-$system.tar.gz" -C ~/.local/bin dot-policy
mkdir -p ~/.local/share/man/man1 && tar -xzf "dot-policy-$version-$system.tar.gz" -C ~/.local/share/man/man1 dot-policy.1
```

`gh attestation verify dot-policy-*.tar.gz --repo sebastienrousseau/dot-policy` says which commit and workflow made it.

## Try it

```sh
go test -race ./...                                   # 100% of statements
go test -run '^$' -fuzz '^FuzzDecide$' -fuzztime 30s  # also FuzzParsePolicy, FuzzGlob
go test -run '^$' -bench . -benchtime 2000x           # one hook call, in process
echo '{"tool_name":"Write","tool_input":{"file_path":"a"},"cwd":"/w"}' |
  go run . check --agent claude --mode ask --policy /path/to/ai-policy.toml
```

| File | What |
| --- | --- |
| `main.go` | `check` and `validate`; the active mode; each agent's output form |
| `policy.go` | `ai-policy.v1`: parsing, validation, per-agent overrides |
| `budget.go` | `[budget]`: the spend, the verdict on a prompt and its output form |
| `floor.toml` | the deny-only floor `dot cli hook check` applies when there is no `ai-policy.toml` |
| `call.go` | what a call names: paths, commands (whatever the tool), hosts, and fields that are no text |
| `eval.go` | tool classes; the verdict on each of them |
| `paths.go` | each name of a path, where links lead, and searches that start above a denied path |
| `words.go` | the readings of a command line: without backslashes, `$'...'`, detours in paths, redirections |
| `starts.go` | where in a part of a command line a command may start: after `then`, behind `sudo -u root`, `xargs` or `bash -c` |
| `system.go` | the system guard, in force under every policy: no deleting, moving or changing permissions in a system directory |
| `glob.go` | the one glob syntax every list uses |

## More

[Development](DEVELOPMENT.md) · [Changes](CHANGELOG.md) · [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md) · [Governance](GOVERNANCE.md)

## Licence

Apache-2.0 OR MIT, at your option.
