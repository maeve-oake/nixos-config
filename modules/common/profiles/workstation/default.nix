{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./fish.nix
  ];

  config = lib.mkIf config.profiles.workstation.enable {
    programs.direnv.enable = true;
    programs._1password.enable = true;
    programs._1password-gui.enable = true;
    programs.t3code.enable = true;

    services.mcpproxy-peer = {
      enable = true;
      user = config.me.username;
      settings = {
        primaryUrl = "https://mcp.lan.ci";
        listen = "127.0.0.1:3333";
      };
      path = with pkgs; [
        nodejs-slim
        nodejs-slim.npm
        go
        uv
      ];
    };

    environment.systemPackages = with pkgs; [
      # dev
      just
      gh
      git
      neovim
      nixfmt
      nixd
      nixpkgs-review
      (vscode-with-extensions.override {
        vscodeExtensions =
          with vscode-marketplace;
          with vscode-extensions;
          [
            # TODO: remove once https://github.com/NixOS/nixpkgs/issues/431934 is resolved.
            (ms-dotnettools.csharp.overrideAttrs (
              lib.optionalAttrs stdenv.hostPlatform.isDarwin {
                env.LANG = "C";
              }
            ))
            ms-dotnettools.vscode-dotnet-runtime
            jnoortheen.nix-ide
            ms-vsliveshare.vsliveshare
            esphome.esphome-vscode
            mkhl.direnv
            ms-vscode.cpptools
          ];
      })

      # shell
      wget
      p7zip
      btop
      usbutils
      pciutils

      plezy
    ];
  };
}
