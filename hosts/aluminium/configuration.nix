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
    ./streamdeck.nix
  ];

  infra.deploy = {
    auto = true;
    fqdn = lib.mkOptionDefault (lib.mkAfter [ "aluminium.me.ow" ]);
  };

  profiles.workstation = {
    enable = true;
    laptop.enable = true;
    samba.enable = true;
    wifi.enable = true;
    work-vpn.enable = true;
  };

  # DE
  profiles.workstation.gnome = {
    enable = true;
    dockItems.middle = [
      "teams-for-linux.desktop"
      "org.gnome.Calendar.desktop"
    ];
  };

  # boot
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.loader.systemd-boot.configurationLimit = 1;

  # fingerprint & login
  security.polkit.enable = true;

  # decouple gnome keyring from pam
  security.pam.services.login.enableGnomeKeyring = lib.mkForce false;

  programs.teams-for-linux = {
    enable = true;
    settings.disablePinch = true;
    watchcat.enable = true;
  };

  programs.framework-privacy-bar.enable = true;

  # Do not remove
  system.stateVersion = "24.05";
}
