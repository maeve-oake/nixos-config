{
  inputs,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    inputs.self.nixosModules.default
    ./hardware-configuration.nix
  ];

  infra.deploy = {
    auto = true;
    fqdn = lib.mkOptionDefault (lib.mkAfter [ "replika.me.ow" ]);
  };

  profiles.workstation = {
    enable = true;
    laptop.enable = true;
    samba.enable = true;
    wifi.enable = true;
    gnome = {
      enable = true;
      dockItems.middle = [ "ke.oa.miaow.desktop" ];
      shellExtensions = [ pkgs.miaow ];
    };
    work-vpn.enable = true;
  };

  # boot
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.lanzaboote.configurationLimit = 3;

  # power & sleep
  networking.networkmanager.wifi.powersave = true;

  # udev rules
  services.udev.extraRules = ''
    # give vboxusers raw access to Windows 1TB module
    SUBSYSTEM=="block", KERNEL=="sd?", ATTRS{serial}=="071C435B161FE558", MODE="0660", GROUP="vboxusers", SYMLINK+="windows-module-disk"
  '';

  services.udev.extraHwdb = ''
    # disable Framework F10 airplane mode key
    evdev:input:b0018v32ACp0006*
     KEYBOARD_KEY_100c6=rotate_display
  '';

  # please stop crashing
  boot.kernelParams = [
    "amdgpu.dcdebugmask=0x10"
  ];

  hardware.rtl-sdr.enable = true;

  users.users.maeve.extraGroups = [
    "plugdev"
  ];

  #flipper udev
  hardware.flipperzero.enable = true;

  # fingerprint & login
  security.polkit.enable = true;

  # decouple gnome keyring from pam
  security.pam.services.login.enableGnomeKeyring = lib.mkForce false;

  programs.framework-privacy-bar.enable = true;

  # packages
  # TODO: re-enable once https://github.com/NixOS/nixpkgs/pull/606755 reaches nixos-unstable.
  # services.ollama = {
  #   enable = true;
  #   package = pkgs.ollama-vulkan;
  # };

  programs.steam.enable = true;
  environment.systemPackages = with pkgs; [
    # apps
    miaow
    calls
    gqrx
    plex-desktop
    darktable
    satdump
  ];

  # Do not remove
  system.stateVersion = "24.05";
}
