{
  inputs,
  config,
  pkgs,
  ...
}:
{
  imports = [
    inputs.self.nixosModules.default
    inputs.decider-efi.nixosModules.default
    ./hardware-configuration.nix
    # ./streaming.nix // moonshine was causing rebuild errors
    # ./network.nix // bonded sfp + eth was causing issues
  ];

  infra.deploy.auto = true;

  # wife <3
  age.secrets.anna-password = { };
  users.users.anna = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [ config.me.wifeKey ];
    hashedPasswordFile = config.age.secrets.anna-password.path;
    shell = pkgs.zsh;
  };
  programs.zsh.enable = true;

  profiles.workstation = {
    enable = true;
    samba.enable = true;
    wifi.enable = true;
    gnome = {
      enable = true;
      dockItems.middle = [
        "ke.oa.miaow.desktop"
        "steam.desktop"
      ];
      shellExtensions = [ pkgs.miaow ];
      powerButtonAction = "suspend";
    };
  };

  services.logind.settings.Login = {
    HandlePowerKey = "suspend";
    "PowerKeyIgnoreInhibited" = true;
  };

  # boot
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.loader.decider = {
    enable = true;
    chainloadPaths = {
      windows = "ce6a9709-944e-4496-9363-1706dac399ee:/EFI/Microsoft/Boot/bootmgfw.efi";
    };
  };

  # power & sleep
  services.displayManager.gdm.autoSuspend = false;

  # re-enumerate UMC204HD on resume instead of reset-resume (breaks audio)
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="1397", ATTR{idProduct}=="0508", ATTR{power/persist}="0"
  '';

  #flipper udev
  hardware.flipperzero.enable = true;

  # fingerprint & login
  services.fprintd = {
    enable = true;
    cs9711 = true;
  };
  security.polkit.enable = true;

  # graphics
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.graphics = {
    enable = true;
  };
  hardware.nvidia = {
    open = true;
    powerManagement.enable = true;
    gpuUnlock.enable = true;
  };

  # camera
  # hardware.isight.enable = true;

  # packages
  programs.steam.enable = true;
  services.steam-lancache-beacon = {
    enable = true;
    baseUrl = "https://lancache.lan.ci";
    user = config.me.username;
  };

  # TODO: remove once turbo includes https://github.com/vercel/turborepo/pull/14365.
  nixpkgs.overlays = [
    (_: prev: {
      turbo-unwrapped = prev.turbo-unwrapped.overrideAttrs {
        postPatch = ''
          substituteInPlace crates/turborepo-{cache,lsp}/src/lib.rs \
            --replace-fail box_patterns deref_patterns
          substituteInPlace crates/turborepo-lsp/src/lib.rs \
            --replace-fail 'box DaemonError::VersionMismatch(message)' \
                           'deref!(DaemonError::VersionMismatch(message))'
          substituteInPlace crates/turborepo-cache/src/multiplexer.rs \
            --replace-fail 'box turborepo_api_client::Error::CacheDisabled { .. }' \
                           'deref!(turborepo_api_client::Error::CacheDisabled { .. })'
        '';
      };
    })
  ];

  environment.systemPackages = with pkgs; [
    # apps
    plex-desktop
    darktable
    ffmpeg
    easyeda-pro
    (modrinth-app.overrideAttrs (old: {
      buildCommand = ''
        gappsWrapperArgs+=(
          --set __NV_DISABLE_EXPLICIT_SYNC 1
        )
      ''
      + old.buildCommand;
    }))
  ];

  services.ollama = {
    enable = true;
    # TODO: remove once https://github.com/NixOS/nixpkgs/pull/594247 reaches nixos-unstable.
    package =
      let
        nvml = pkgs.cudaPackages.cuda_nvml_dev;
      in
      (pkgs.ollama-cuda.override {
        buildEnv = args: pkgs.buildEnv (args // { paths = args.paths ++ [ (pkgs.lib.getLib nvml) ]; });
      }).overrideAttrs
        (old: {
          buildInputs = old.buildInputs ++ [ nvml ];
        });
  };

  monitoring = {
    logs.system.enable = true;
    metrics.enable = true;
    metrics.gpu = "nvidia";
  };

  # Do not remove
  system.stateVersion = "24.05";
}
