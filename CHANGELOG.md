# Changelog

The dot family releases together, and every member has the same version.
A version without a change in this program says so.

## [Unreleased]

- A budget finds the `dot-ai` of a package in `/usr/local/bin` or `/usr/bin`. It looked in `~/.local/bin` only, and blocked every prompt elsewhere.

## [0.2.583]

- First release from a repository of its own. Until 0.2.582 the program was a
  part of [dotfiles](https://github.com/sebastienrousseau/dotfiles), and its history came along.
- `budget` asks `dot-ai` what was spent, which was called `dot-ai-tui`. `DOT_AI_BIN` takes the place of `DOT_AI_TUI_BIN`.
