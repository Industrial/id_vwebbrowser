{
  description = "id_vwebbrowser: A minimal WebKitGTK browser on Voltaic + id_effect: id_effect owns the program, GTK owns one thread";

  # Consumers set `inputs.nixpkgs.follows`, so this pin only matters for
  # building the repository on its own. The flake takes nothing from devenv:
  # devenv.nix is the development environment, this file is what consumers get.
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # uBlock Origin's own filter lists (uAssets), for the ad blocking (#565).
    # Not read through `inputs`: nix/package.nix takes its locked rev and
    # narHash from flake.lock, so the package builds the same from the flake
    # or on its own (and from a consumer's copy of this repository). Tracks
    # master on purpose: YouTube's countermeasures change weekly, and the
    # lock bump is what keeps the lists fresh (README "Keeping the lists fresh").
    vwebbrowser-uassets = {
      url = "github:uBlockOrigin/uAssets";
      flake = false;
    };

    # EasyList and EasyPrivacy, the ad and tracker lists (#708): their
    # published branch (gh-pages: the built lists, ~2 MB as a tarball). Read
    # from flake.lock by nix/package.nix, like vwebbrowser-uassets.
    vwebbrowser-easylist = {
      url = "github:easylist/easylist/gh-pages";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    ...
  }: let
    systems = ["x86_64-linux" "aarch64-linux"];
    forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
  in {
    packages = forAllSystems (pkgs: rec {
      vwebbrowser = pkgs.callPackage ./nix/package.nix {};
      default = vwebbrowser;
    });

    overlays.default = final: _prev: {
      vwebbrowser = final.callPackage ./nix/package.nix {};
    };

    # The package builds with its tests on (the Voltaic `test` blocks).
    checks = forAllSystems (pkgs: {
      package = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      package-claims = pkgs.callPackage ./nix/package-claims.nix {pkg = self.packages.${pkgs.stdenv.hostPlatform.system}.default;};
    });

    # The NixOS VM tests (a real X11 session browsing an HTTPS site; the same
    # behind an egress firewall; a virtual FIDO2 key). Not in `checks`: they
    # need KVM and minutes each, so `nix flake check` and CI leave them out.
    #   nix build .#vmTests.x86_64-linux.vwebbrowser-vm -L
    vmTests.x86_64-linux = let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
    in {
      vwebbrowser-vm = import ./nix/vm-test.nix {inherit pkgs;};
      vwebbrowser-egress-vm = import ./nix/egress-vm-test.nix {inherit pkgs;};
      vwebbrowser-webauthn-vm = import ./nix/webauthn-vm-test.nix {inherit pkgs;};
    };

    formatter = forAllSystems (pkgs: pkgs.alejandra);
  };
}
