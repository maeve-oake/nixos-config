{
  inputs,
  config,
  lib,
  pkgs,
  onlyArm,
  onlyX86,
  ...
}:
{
  imports = [
    inputs.nix-index-database.nixosModules.nix-index
    inputs.nix-flatpak.nixosModules.nix-flatpak
    ./gnome
    ./laptop
    ./samba
    ./wifi
    ./work-vpn
    ./fish.nix
    ./localisation.nix
    ./network.nix
    ./user.nix
  ];

  config = lib.mkIf config.profiles.workstation.enable {
    # boot
    boot.loader.timeout = 0;
    boot.splash = {
      enable = lib.mkDefault true;
      themePackage = pkgs.plymouth-1975-theme;
      theme = "1975";
    };

    environment.sessionVariables = lib.optionalAttrs (!config.hardware.nvidia.enabled) {
      NIXOS_OZONE_WL = "1"; # fix electron blur
    };

    boot.secureboot.enable = pkgs.stdenv.hostPlatform.isx86_64;

    programs.nh = {
      enable = true;
      flake = "/etc/nixos";
    };

    # pkgs
    # virtualisation.virtualbox.host.enable = true;
    services.fwupd.enable = true;
    services.flatpak.enable = true;
    services.flatpak.packages = [ "com.bambulab.BambuStudio" ];
    environment.systemPackages =
      with pkgs;
      [
        # apps
        element-desktop
        gimp
        grok-bot
      ]
      ++ onlyArm [
        telegram-desktop
        legcord
        firefox
      ]
      ++ onlyX86 [
        # fix scroll lag (telegramdesktop/tdesktop#31512)
        (telegram-desktop.overrideAttrs (old: {
          qtWrapperArgs = old.qtWrapperArgs ++ [
            "--set"
            "__EGL_VENDOR_LIBRARY_FILENAMES"
            "/dev/null"
          ];
        }))
        (microsoft-edge.override {
          commandLineArgs = [
            "--enable-features=TouchpadOverscrollHistoryNavigation${lib.optionalString config.hardware.nvidia.enabled ",Vulkan,VulkanFromANGLE"}"
            "--disable-features=GlobalShortcutsPortal,msFeatureGroupNewLookAndFeelHoldout,ElasticOverscroll" # https://issues.chromium.org/issues/404298968
          ]
          ++ lib.optionals config.hardware.nvidia.enabled [
            # Edge's Vulkan initialization fails on Wayland with NVIDIA.
            "--ozone-platform=x11"
            "--use-vulkan"
            "--use-angle=vulkan"
          ];
        })
        discord
      ];
  };
}
