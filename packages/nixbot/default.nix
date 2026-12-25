{ inputs, pkgs, ... }:
let
  upstream = inputs.nixbot;
  package = pkgs.python3.pkgs.callPackage "${upstream}/packages/nixbot.nix" {
    inherit (pkgs) nix-eval-jobs;
    nixbot-cli = pkgs.python3.pkgs.callPackage "${upstream}/packages/nixbot-cli.nix" { };
  };
in
package.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [
    ./patches/shared-publications.patch
    ./patches/awaited-lifecycle.patch
    ./patches/native-upload-ui.patch
    ./patches/live-log-state.patch
    ./patches/existing-checks.patch
  ];
})
