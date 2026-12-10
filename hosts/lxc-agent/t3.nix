{ pkgs, ... }:
{
  programs.t3code.server = {
    enable = true;
    user = "agent";
    group = "agent";
  };

  environment.systemPackages = with pkgs; [
    ripgrep
    gh
    go
    python3
    temurin-bin-25
    git
  ];
}
