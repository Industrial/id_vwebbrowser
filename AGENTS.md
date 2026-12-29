# Agent instructions

id_vwebbrowser is one small tool in its own repository: a crate (`id_vwebbrowser`, binary
`vwebbrowser`) and a flake (package, overlay, checks). It is part of a set of `id_v*`
tools kept on each other's latest releases by
[equilibrium](https://github.com/Industrial/equilibrium). It was extracted from
nixos-dotfiles `rust/tools/vwebbrowser`, which consumes the tagged release.

## Layout

| Path | What |
|------|------|
| `src/*.vlt` | The Voltaic source, compiled by `build.rs` into `OUT_DIR` |
| `src/lib.rs`, `src/main.rs` | `include!`s of the generated Rust, and the entry point |
| `nix/package.nix` | The package, from `Cargo.lock` alone (no generated Cargo.nix); the filter lists from `flake.lock`, converted at build time by `vwebbrowser-filtergen` |
| `nix/package-claims.nix` | Eval-time claims on the package (a flake check) |
| `nix/*vm-test.nix` | NixOS VM tests, `vmTests` in the flake (KVM; not in `checks`) |
| `flatpak/` | The Flatpak manifest, desktop file, metainfo and icon |
| `devenv.nix` | The development environment; `flake.nix` never imports it |

## Commands

Run everything through devenv; nothing else is assumed on PATH.

```sh
devenv shell -- check       # fmt, clippy -D warnings, tests
devenv shell -- check-nix   # alejandra, nix flake check
devenv shell -- coverage    # cargo llvm-cov, then id_vcov report (not a gate yet)
devenv test                 # check and check-nix: the CI gate
```

## Rules

- The binary name (`vwebbrowser`) never changes: hosts, units and scripts call it.
- Source is Voltaic (`.vlt`) on id_effect. Hand-written Rust only in `rust` blocks
  where a system call needs it. No hand-rolled loops, timers or retries around
  effects.
- Voltaic and id_effect are pinned exactly (`=x.y.z`).
- `Cargo.lock` is committed and is what Nix builds from. Never hand-edit it.
- Commits are conventional (`feat:`, `fix:`, `chore:` …): equilibrium picks the
  next release version from them.

## Releases

A tag `vX.Y.Z` is a release. `publish.yml` checks the tag against Cargo.toml's
version, creates the GitHub Release, attaches the binary, SBOM and build
provenance. Not on crates.io (a git dependency; `publish = false`). Tags are not signed. Flake consumers pin
the tag (`github:Industrial/id_vwebbrowser/vX.Y.Z`), and equilibrium moves that pin.
