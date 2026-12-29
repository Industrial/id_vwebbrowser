# Changelog

## 0.5.1 - 2026-12-29

First version in its own repository: extracted from
[nixos-dotfiles](https://github.com/Industrial/nixos-dotfiles) `rust/tools/vwebbrowser`
with its history, at the version it had there. The binaries are still `vwebbrowser` and
`vwebbrowser-filtergen`. The filter lists are this flake's inputs
(`vwebbrowser-easylist`, `vwebbrowser-uassets`), pinned at the revisions nixos-dotfiles
had locked. The NixOS VM tests are `vmTests`. Not on crates.io (a git dependency).
