{
  inputs,
  config,
  ...
}:
{
  imports = [
    inputs.self.nixosModules.default
    ./nixbot.nix
    ./remote-builders.nix
  ];

  profiles.server.enable = true;

  nix.settings = {
    extra-substituters = [ "https://nix-community.cachix.org?priority=100" ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  lxc = {
    enable = true;
    cores = 10;
    memory = 32768;
    diskSize = 100;
  };

  users.users.root.openssh.authorizedKeys.keys = [
    # anya uses lxc-builder as a remote builder for x86_64-linux stuff
    config.me.wifeKey
  ];

  infra.deploy.sshKeys = [
    config.me.deployKey
    config.me.wifeKey # anya manages lxc-builder so needs to deploy to it
  ];

  system.stateVersion = "25.11";
}
