# Changelog

## 0.5.5 - 2027-01-02

### Fixes and other changes

- chore(deps): bump 2 dependencies to their latest releases (#12) (61e08c2)

## 0.5.4 - 2027-01-01

### Fixes and other changes

- chore(deps): bump 8 dependencies to their latest releases (#9) (88cc28a)

## 0.5.3 - 2026-12-31

### Fixes and other changes

- fix(deps): back to id_effect 0.13.0 (#6) (13ed570)

## 0.5.2 - 2026-12-30

### Fixes and other changes

- chore(deps): bump 8 dependencies to their latest releases (#4) (68d1ecd)
- ci: build and lint the Flatpak on release tags (#1) (17283ce)

## 0.5.1 - 2026-12-29

First version in its own repository: extracted from
[nixos-dotfiles](https://github.com/Industrial/nixos-dotfiles) `rust/tools/vwebbrowser`
with its history, at the version it had there. The binaries are still `vwebbrowser` and
`vwebbrowser-filtergen`. The filter lists are this flake's inputs
(`vwebbrowser-easylist`, `vwebbrowser-uassets`), pinned at the revisions nixos-dotfiles
had locked. The NixOS VM tests are `vmTests`. Not on crates.io (a git dependency).
