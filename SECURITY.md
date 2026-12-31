<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->
<!-- Copyright (c) 2026 Sebastien Rousseau -->

# Security Policy

## Reporting a Vulnerability

Please report it [privately on GitHub](https://github.com/sebastienrousseau/dot-policy/security/advisories/new), not in a public issue. Say which version (`dot-policy --version`), which system, and how to make it happen. You get an answer within 14 days. A repair ships with the next release of the family, or sooner when it is serious.

## Supported Versions

The latest release.

## What It May Do

- It is a guard for mistakes and for agents that were misled, not a sandbox: what it lets through runs with the rights of the user.
- When a policy cannot be read, the built-in floor in `floor.toml` is in force. It never fails open.
- It opens no network. A way around it is a vulnerability: please report it privately.

## Checking a Release

[README.md](README.md#check-a-release) has the commands.
