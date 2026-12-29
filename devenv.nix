# The development environment, for people and agents alike.
#
#   devenv shell             a shell with the toolchain; installs the git hooks, runs none
#   devenv shell -- CMD      one command with the toolchain, no interactive shell
#   devenv shell -- coverage line coverage of the .vlt source (id_vcov report)
#   devenv test              the gate CI runs: `check`, then `check-nix`
#
# `check` is cargo only (no `cargo package`: the crate is not for crates.io),
# `check-nix` builds the flake's checks (the package, tests in the Nix sandbox).
{pkgs, ...}: let
  # llvm-cov and llvm-profdata must read the profiles rustc writes, so they come
  # from the LLVM rustc itself was built with, not from whatever llvm is newest.
  inherit (pkgs.rustc.llvmPackages) llvm;
in {
  languages.rust.enable = true;

  packages = [
    pkgs.alejandra
    pkgs.git
    pkgs.gitleaks
    pkgs.gh
    pkgs.cargo-llvm-cov
    # What gtk4-sys, webkit6-sys and soup3-sys look up through pkg-config, and
    # libudev for the security keys (authenticator). Keep in step with
    # nix/package.nix. No sqlite: sqlx-sqlite builds its bundled copy.
    pkgs.pkg-config
    pkgs.glib
    pkgs.glib-networking
    pkgs.gtk4
    pkgs.webkitgtk_6_0
    pkgs.libsoup_3
    pkgs.cairo
    pkgs.pango
    pkgs.gdk-pixbuf
    pkgs.graphene
    pkgs.harfbuzz
    pkgs.udev
  ];

  env = {
    LLVM_COV = "${llvm}/bin/llvm-cov";
    LLVM_PROFDATA = "${llvm}/bin/llvm-profdata";
  };

  scripts = {
    check.exec = ''
      set -euo pipefail
      cargo fmt --check
      cargo clippy --locked --all-targets -- -D warnings
      cargo test --locked
    '';
    check-nix.exec = ''
      set -euo pipefail
      git ls-files -z "*.nix" | xargs -0 alejandra --check --quiet
      nix flake check -L
    '';
    # Voltaic's generated Rust lives in OUT_DIR, under target/, which
    # cargo-llvm-cov's default ignore pattern hides; the report keeps it and
    # drops only the toolchain and dependencies. id_vcov (from its flake) maps
    # the generated lines onto the .vlt lines. Reported, not gated yet.
    coverage.exec = ''
      set -euo pipefail
      cargo llvm-cov --locked --no-report
      cargo llvm-cov report --no-default-ignore-filename-regex \
        --ignore-filename-regex '/rustc/|/\.cargo/(registry|git)/|/nix/store/' \
        --lcov --output-path target/cov.lcov
      nix run github:Industrial/id_vcov/v0.1.0 -- report --lcov target/cov.lcov
    '';
  };

  # Hooks run at commit time only; entering the shell installs them and runs nothing.
  git-hooks.hooks = {
    rustfmt.enable = true;
    alejandra.enable = true;
    gitleaks = {
      enable = true;
      name = "gitleaks";
      # gitleaks shells out to git, which the hook environment does not have.
      entry = "${pkgs.writeShellScript "gitleaks-staged" ''
        export PATH=${pkgs.git}/bin:$PATH
        exec ${pkgs.gitleaks}/bin/gitleaks git --pre-commit --staged --redact --no-banner
      ''}";
      pass_filenames = false;
    };
  };

  enterTest = ''
    check
    check-nix
  '';
}
