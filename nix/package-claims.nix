# The package's claims, checked when the flake is evaluated (formerly
# default.assay.nix in nixos-dotfiles): the pins come from flake.lock, the
# vendored Readability.js matches its hashes, every git dependency has a hash,
# and the wrapper carries the filter directory and the dictionaries.
{
  lib,
  pkgs,
  pkg,
}: let
  lock = builtins.fromJSON (builtins.readFile ../flake.lock);
  locked = input: lock.nodes.${lock.nodes.root.inputs.${input}}.locked;
  manifest = builtins.fromTOML (builtins.readFile ../Cargo.toml);
  cargoLock = builtins.fromTOML (builtins.readFile ../Cargo.lock);
  claims = {
    versionIsTheCrateVersion = pkg.version == manifest.package.version;
    mainProgram = pkg.meta.mainProgram == "vwebbrowser";
    bundlesSqlite = pkg.dontCargoUseSystemLibs or false;
    gitSourcesHashed =
      builtins.attrNames pkg.passthru.cargoGitHashes
      == map (p: "${p.name}-${p.version}") (builtins.filter (p: lib.hasPrefix "git+" (p.source or "")) cargoLock.package);
    easylistFromTheLock = [pkg.passthru.easylist.rev pkg.passthru.easylist.outputHash] == [(locked "vwebbrowser-easylist").rev (locked "vwebbrowser-easylist").narHash];
    uassetsFromTheLock = [pkg.passthru.uassets.rev pkg.passthru.uassets.outputHash] == [(locked "vwebbrowser-uassets").rev (locked "vwebbrowser-uassets").narHash];
    uassetsLists = builtins.attrNames pkg.passthru.trustedLists == ["ublock-filters" "ublock-privacy" "ublock-quick-fixes" "ublock-unbreak"];
    onlyUassetsAreTrusted = !(builtins.any (lib.hasPrefix "ublock-") (builtins.attrNames pkg.passthru.filterLists));
    convertsAtBuildTime = lib.hasInfix "vwebbrowser-filtergen $out/share/vwebbrowser/filters" pkg.postInstall;
    wrapperSetsFilterDir = lib.hasInfix "--set-default VWEBBROWSER_FILTER_DIR" pkg.preFixup;
    wrapperAddsDictionaries = lib.hasInfix (builtins.unsafeDiscardStringContext "--suffix XDG_DATA_DIRS : ${pkgs.hunspellDicts.en_US}/share") pkg.preFixup;
    readabilityMatchesThePin =
      lib.mapAttrs (file: _: builtins.hashFile "sha256" (../src/readability + "/${file}")) pkg.passthru.readability.sha256
      == pkg.passthru.readability.sha256;
    shipsMigrations = builtins.pathExists "${pkg.src}/migrations/0001_site_settings.sql";
  };
  failed = builtins.attrNames (lib.filterAttrs (_: ok: !ok) claims);
in
  assert lib.assertMsg (failed == []) "vwebbrowser package claims failed: ${toString failed}";
    pkgs.runCommand "vwebbrowser-package-claims" {} "touch $out"
