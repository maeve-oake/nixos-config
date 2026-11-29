{
  pkgs,
  config,
  lib,
  ...
}:
let
  mkMounts =
    server: credentials: mounts:
    lib.attrsets.mapAttrs (name: share: {
      device = "//${server}/${share}";
      fsType = "cifs";
      options = [
        "x-systemd.automount"
        "noauto"
        "x-systemd.idle-timeout=5s"
        "x-systemd.device-timeout=5s"
        "x-systemd.mount-timeout=5s"
        "soft"
        "uid=${toString config.users.users.${config.me.username}.uid}"
        "gid=${toString config.users.groups.users.gid}"
        "credentials=${credentials}"
      ];
    }) mounts;
in
{
  options.profiles.workstation.samba.enable = lib.mkEnableOption "Samba mounts workstation profile";

  config = lib.mkIf config.profiles.workstation.samba.enable {
    profiles.workstation.enable = lib.mkForce true;

    age.secrets."samba-client/maeve-mynah" = { };
    age.secrets."samba-client/anna-mynah" = { };
    environment.systemPackages = with pkgs; [
      cifs-utils
      gocryptfs
    ];

    services.rsync = {
      enable = true;
      jobs.screenshots = {
        sources = [ "${config.users.users.${config.me.username}.home}/Pictures/Screenshots/" ];
        destination = "/mnt/mynah/maeve/pictures/screenshots/${config.networking.hostName}/";
        settings = {
          recursive = true;
          times = true;
        };
        user = config.me.username;
        group = "users";
        timerConfig = {
          OnCalendar = "hourly";
          Persistent = true;
        };
      };
    };

    # prevent hibernation conflict
    systemd.services.rsync-job-screenshots.after = [ "systemd-suspend-then-hibernate.service" ];

    fileSystems =
      (mkMounts "share.lan.ci" config.age.secrets."samba-client/maeve-mynah".path {
        "/mnt/mynah/maeve" = "maeve";
      })
      // (mkMounts "share.lan.al" config.age.secrets."samba-client/anna-mynah".path {
        "/mnt/anna-mynah/maeve" = "maeve";
        "/mnt/anna-mynah/oake" = "oake";
      });
  };
}
